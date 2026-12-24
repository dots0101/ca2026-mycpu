// SPDX-License-Identifier: MIT
// MyCPU is freely redistributable under the MIT License. See the file
// "LICENSE" for information on usage and redistribution of this file.

package mycpu.rv32im

import chisel3._
import chisel3.util._

/** The four divisions of the M extension. The values are in the order of funct3: an
  * instruction's `DivOp` is the low two bits of its funct3 (Unprivileged spec, "M" extension).
  */
object DivOp extends ChiselEnum {
  val Div, Divu, Rem, Remu = Value
}

/** A division request: `dividend` op `divisor`. */
class DivRequest extends Bundle {
  val op       = DivOp()
  val dividend = UInt(32.W)
  val divisor  = UInt(32.W)
}

/** The states of [[Divider]]: waiting for a request; the setup cycle; the iterations; the cycle
  * of the response.
  */
object DivState extends ChiselEnum {
  val Idle, Setup, Iterate, Finish = Value
}

/** The iterative divider (T2-03): a restoring radix-2 divider that finds one quotient bit per
  * iteration, most significant first, working on the magnitudes of the operands.
  *
  * '''Handshake.''' A request is accepted in a cycle in which `req.valid` and `req.ready` are both
  * high (`req.fire`); the operands are captured then and need not be held. `req.ready` is high
  * only when the unit is idle, so a requester that keeps `req.valid` high while it waits is not
  * served twice. Every accepted request gets exactly one response, unless `kill` ends it first:
  * `resp.valid` is high for exactly one cycle, with the result in `resp.bits`. There is no
  * `resp.ready`: the requester takes the response in that cycle. `busy` is high from the cycle
  * after `req.fire` up to and including the cycle of the response, or of the `kill` that ends
  * the request.
  *
  * '''Latency''' is the number of cycles from `req.fire` to `resp.valid`: if the request fires in
  * cycle 0, the response is in cycle `latency`, and the next request can fire in cycle
  * `latency + 1`. There are exactly two options (EX-08 assigns one per student):
  *
  *   - [[Divider.DIV_LATENCY]] = 34: 1 setup cycle (magnitudes and the sign of the result), 32
  *     iterations of one cycle each, and 1 cycle that fixes the sign and presents the response.
  *   - [[Divider.DIV_LATENCY_TWO_CYCLE]] = 66: the same, but every iteration takes two cycles. The
  *     first registers the trial subtraction, the second commits or restores: 1 + 64 + 1 cycles.
  *
  * Division by zero and the signed overflow (the most negative number divided by -1) do not
  * iterate: the response comes in the setup cycle, a latency of 1 with either option, with the
  * results the specification gives (Unprivileged spec, "M" extension, division operations).
  *
  * '''Kill.''' `kill` abandons the request in progress, if there is one. In a cycle in which
  * `kill` is high, whatever the state:
  *
  *   - no request is accepted: `req.ready` is low, so there is no `req.fire`. A request that is
  *     still wanted stays on the port and fires in the first cycle without `kill`;
  *   - no response is given: `resp.valid` is low, also in the cycle in which the response would
  *     have come. The abandoned request never gets one;
  *   - the unit is idle after the next clock edge. In the first cycle without `kill`, `busy` is
  *     low and `req.ready` is high, and nothing of the abandoned request is left.
  *
  * So an accepted request ends in exactly one of two ways, a response or a cycle with `kill`,
  * and never in both. `kill` may be held for any number of cycles, and does nothing more when
  * the unit is idle. A pipeline connects it to the flush of the stage that holds the division:
  * when a trap is taken while the division is in progress (T4-04), the division is abandoned in
  * that cycle, and it starts from the beginning when the instruction is fetched again.
  *
  * '''Combinational paths.''' `req.ready` and `resp.valid` depend on the state and on `kill`;
  * `busy` and `resp.bits` depend on registers only; no output depends on `req.valid` or
  * `req.bits`. A requester may therefore derive `req.valid` and `req.bits` from any output of
  * the unit, but `kill` must not depend on `req.ready` or on `resp.valid` in the same cycle: that
  * is a combinational loop, which firtool refuses. `busy` is free of that restriction.
  *
  * @param latency
  *   one of [[Divider.latencies]]
  * @param mutant
  *   a bug to inject for negative tests, one of [[Divider.mutants]]; `None` in real builds
  */
class Divider(val latency: Int = Divider.DIV_LATENCY, mutant: Option[String] = None) extends Module {
  require(Divider.latencies.contains(latency), s"latency $latency: the options are ${Divider.latencies.mkString(", ")}")
  require(mutant.forall(Divider.mutants.contains), s"unknown mutant ${mutant.getOrElse("")}")

  val io = IO(new Bundle {
    val req  = Flipped(Decoupled(new DivRequest))
    val resp = Valid(UInt(32.W))
    val kill = Input(Bool())
    val busy = Output(Bool())
  })

  /** Whether an iteration takes two cycles (the 66-cycle option). */
  private val twoCycle = latency == Divider.DIV_LATENCY_TWO_CYCLE

  // `state` is the only register with a reset. The others are written before they are read: `op`,
  // `quotient` and `divisor` when a request fires, the trial registers in the first half of each
  // iteration, the rest in the setup cycle. What is left in them from an earlier request,
  // finished or killed, is never used.
  val state = RegInit(DivState.Idle)
  val op    = Reg(DivOp())
  // `quotient` and `divisor` hold the operands as given from the request to the setup cycle, and
  // their magnitudes afterwards. While iterating, `quotient` is also the shift register that
  // gives up the dividend's bits at the top and takes in the quotient's bits at the bottom.
  val quotient  = Reg(UInt(32.W))
  val divisor   = Reg(UInt(32.W))
  val remainder = Reg(UInt(32.W))
  val count     = Reg(UInt(5.W)) // the number of iterations done, modulo 32
  // the two-cycle option only (with the other option they are unused, and firtool removes them):
  // which half of an iteration this is, and the registered trial
  val commit_phase     = Reg(Bool())
  val trial_fits       = Reg(Bool())
  val trial_difference = Reg(UInt(32.W))
  // whether the unsigned result of the iterations must be negated, decided in the setup cycle
  val negate_result = Reg(Bool())

  val is_signed       = op === DivOp.Div || op === DivOp.Rem
  val wants_remainder = op === DivOp.Rem || op === DivOp.Remu

  when(io.req.fire) {
    op       := io.req.bits.op
    quotient := io.req.bits.dividend
    divisor  := io.req.bits.divisor
  }

  val divide_by_zero = divisor === 0.U
  // [CA26: Exercise 2.4] Special cases and signs
  // Contract: in the setup cycle `quotient` and `divisor` still hold the operands as given.
  // `is_special` is true for the two operand pairs to which the specification gives a result
  // without a division, and `special_quotient` and `special_remainder` are the results it gives
  // (Unprivileged spec, "M" extension, division operations and the table of their special
  // cases; handout §T2.3).
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  val overflow   = is_signed && quotient === "h80000000".U && divisor === "hffffffff".U // 只有最小負數除以負一無法以有號 32 位表示。
  val is_special = divide_by_zero || overflow
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  val special_quotient = Mux(divide_by_zero, "hffffffff".U, quotient) // 除零回全一，溢位保留被除數。
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  val special_remainder = Mux(divide_by_zero, quotient, 0.U) // 除零餘數為被除數，溢位則為零。
  val special_result    = Mux(wants_remainder, special_remainder, special_quotient)

  when(state === DivState.Setup) {
    remainder    := 0.U
    count        := 0.U
    commit_phase := false.B
  }
  // [CA26: Exercise 2.4] Special cases and signs
  // Contract: the iterations divide two unsigned numbers. In the setup cycle, `quotient` and
  // `divisor` are replaced by the numbers to divide, which for a signed operation are the
  // magnitudes of the operands, and `negate_result` records whether the unsigned result that
  // the operation returns (the quotient or the remainder) must be negated afterwards. Signed
  // division rounds toward zero, and dividend = divisor x quotient + remainder holds
  // (Unprivileged spec, "M" extension; bootcamp 2.4 and 2.7 for two's complement).
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  when(state === DivState.Setup) { // 開始除法前先處理符號
    val negA = is_signed && quotient(31) // 辨認有號負被除數
    val negB = is_signed && divisor(31)  // 辨認有號負除數
    when(negA) { quotient := 0.U - quotient } // 負被除數轉成絕對值
    when(negB) { divisor := 0.U - divisor } // 負除數轉成絕對值
    negate_result := Mux(wants_remainder, negA, negA ^ negB) // 餘數跟隨被除數的符號，商看兩數是否異號
  }

  // The iterations. Invariant, before and after each one: `remainder` and the top bits of
  // `quotient` are what is left of the dividend, the low `count` bits of `quotient` are the
  // quotient bits found so far, and `remainder` is less than `divisor` (which is not 0 here).
  // After 32 iterations `quotient` and `remainder` are the unsigned results. With `twoCycle`,
  // an iteration takes two cycles, and its second cycle subtracts nothing: it works from what
  // the first one left in the registers of the two-cycle option.
  val last_step = WireDefault(false.B)
  // [CA26: Exercise 2.3] The iteration step
  // Contract: while `state` is `Iterate`, each iteration is one step of restoring division: it
  // finds the next quotient bit and keeps the invariant above. `last_step` is high in the cycle
  // that completes the 32nd iteration (bootcamp 2.4 for widths, 2.7 for a datapath under a state
  // machine; handout §T2.3).
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  when(state === DivState.Iterate) { // 只在迭代狀態執行除法步驟
    val next                                   = Cat(remainder, quotient(31)) // 將下一位被除數移入部分餘數
    val diff                                   = next - divisor               // 部分餘數小於除數，33 位試減足以保留借位
    val fits                                   = !diff(32)                    // 沒有借位代表本輪商為一
    def advance(ok: Bool, reduced: UInt): Unit = {                            // 共用單拍和雙拍模式的更新邏輯
      remainder := Mux(ok, reduced, next(31, 0)) // 試減成功才採用差值，否則保留原餘數
      quotient  := Cat(quotient(30, 0), ok)      // 商左移並補入新算出的位元
      last_step := count.andR                    // 計數器全一表示最後一輪
      count     := count + 1.U                   // 推進迭代計數
    }
    if (twoCycle) { // 雙拍模式將試減與更新分開
      commit_phase       := !commit_phase // 在兩個階段之間交替
      when(!commit_phase) { // 第一拍暫存試減結果
        trial_fits       := fits          // 記下能否扣除除數
        trial_difference := diff(31, 0)   // 保存候選餘數的低 32 位
      }.otherwise { advance(trial_fits, trial_difference) } // 第二拍使用上一拍的試減結果
    } else { advance(fits, diff(31, 0)) } // 單拍模式立即更新商和餘數
  }

  val unsigned_result = Mux(wants_remainder, remainder, quotient)
  // [CA26: Exercise 2.4] Special cases and signs
  // Contract: the result of the operation, from the unsigned result of the iterations and the
  // sign decided in the setup cycle.
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  val signed_result = Mux(negate_result, 0.U - unsigned_result, unsigned_result) // 最後一步才恢復結果符號。
  val result        = if (mutant.contains("no-sign-fix")) unsigned_result else signed_result
  io.resp.bits := Mux(state === DivState.Setup, special_result, result)

  // [CA26: Exercise 2.5] Handshake, state transitions and kill
  // Contract: drive `req.ready`, `busy` and `resp.valid` and move `state` as the class comment
  // defines the handshake, the latency, `kill` and the combinational paths. `Setup` lasts one
  // cycle and answers the special cases in it; `Iterate` ends with `last_step`; `Finish` lasts
  // one cycle and presents `result`. In a cycle with `kill` nothing is accepted, nothing is
  // answered, and the next state is `Idle` (bootcamp 2.6 for `Decoupled` and `Valid`, 2.7 for
  // state machines; handout §T2.4).
  // Divider｜以逐位試減計算商和餘數，另處理符號、除零、溢位與取消。
  io.busy      := state =/= DivState.Idle // 非閒置時標示忙碌
  io.req.ready := !io.busy && !io.kill    // 只有閒置且未取消時可收新請求
  io.resp.valid := !io.kill && (state === DivState.Finish || (state === DivState.Setup && is_special)) // 一般結果在完成階段有效，特殊情況可提早返回
  when(io.kill) { state := DivState.Idle }.otherwise { // 取消優先，捨棄進行中的運算
    switch(state) { // 按目前狀態決定下個週期
      is(DivState.Idle) { when(io.req.fire) { state := DivState.Setup } } // 握手成功才開始處理
      is(DivState.Setup) { state := Mux(is_special, DivState.Idle, DivState.Iterate) } // 特例立即結束，其餘進入逐位試減
      is(DivState.Iterate) { when(last_step) { state := DivState.Finish } } // 最後一次迭代後準備輸出
      is(DivState.Finish) { state := DivState.Idle } // 送出結果後回到閒置
    }
  }
}

object Divider {

  /** The latency of the reference divider: 1 setup cycle, 32 iterations, 1 sign fix-up. */
  val DIV_LATENCY = 34

  /** The latency of the divider that spends two cycles per quotient bit: 1 + 64 + 1. */
  val DIV_LATENCY_TWO_CYCLE = 66

  /** The latency of a request that needs no iteration (division by zero, signed overflow). */
  val EARLY_OUT_LATENCY = 1

  /** The two latency options. */
  val latencies: Seq[Int] = Seq(DIV_LATENCY, DIV_LATENCY_TWO_CYCLE)

  /** The bugs `mutant` can inject. `no-sign-fix` returns the unsigned result of the iterations
    * without the sign fix-up, so a signed operation whose result is negative gives a wrong one.
    */
  val mutants: Set[String] = Set("no-sign-fix")
}

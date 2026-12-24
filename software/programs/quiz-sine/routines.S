// SPDX-License-Identifier: MIT
// quiz-sine: write the routines of Problem D of the quiz here, in RV32I
// assembly. The contracts are in quiz-sine.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// The harness gives no table: the coefficients A, B and C of quiz_sinq are yours
// to derive and to place (quiz-sine.h says how), and so is Q = 1024.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = the BF16 pattern of the binary32 pattern a0 (no NaN)  # 函式入口
    # 低半剛好 0x8000 時，保留部分是奇數才進位，結果必為偶數。
    srli t0,a0,16  # a0 邏輯右移並補零，位數 16，結果存入 t0
    andi t0,t0,1  # t0 以遮罩保留位元 1，結果存入 t0
    li t1,32767  # 將常數 32767 載入 t1
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    add a0,a0,t1  # a0 加上 t1，結果存入 a0
    srli a0,a0,16  # a0 邏輯右移並補零，位數 16，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of the angle a0 is negative  # 函式入口
    # bit 11 記半圈，低十一位超過四分之一圈時鏡射。
    srli a1,a0,11  # a0 邏輯右移並補零，位數 11，結果存入 a1
    andi a1,a1,1  # a1 以遮罩保留位元 1，結果存入 a1
    andi a0,a0,2047  # a0 以遮罩保留位元 2047，結果存入 a0
    li t0,1024  # 將常數 1024 載入 t0
    bleu a0,t0,1f  # a0 無號小於等於 t0 時跳至 1f
    li t0,2048  # 將常數 2048 載入 t0
    sub a0,t0,a0  # t0 減去 a0，結果存入 a0
1:  # 區域跳轉目標 1
    ret  # 返回呼叫端
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, the product below 2^32  # 函式入口
    # 題目保證乘積放得進 32 位，直接捨棄低十五位。
    li t0,0  # 將常數 0 載入 t0
1:  # 區域跳轉目標 1
    andi t1,a1,1  # a1 以遮罩保留位元 1，結果存入 t1
    beqz t1,2f  # t1 為零 時跳至 2f
    add t0,t0,a0  # t0 加上 a0，結果存入 t0
2:  # 區域跳轉目標 2
    srli a1,a1,1  # a1 邏輯右移並補零，位數 1，結果存入 a1
    slli a0,a0,1  # a0 左移 1，結果存入 a0
    bnez a1,1b  # a1 非零 時跳至 1b
    srli a0,t0,15  # t0 邏輯右移並補零，位數 15，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q  # 函式入口
    # B−C=18653，3B−5C=51421，得到 C=2269、B=20922。每次呼叫都要單獨截位。
    addi sp,sp,-16  # 配置堆疊空間
    sw ra,12(sp)  # 寫入整字，來源為 ra，位置 12(sp)
    slli a0,a0,5  # a0 左移 5，結果存入 a0
    sw a0,8(sp)  # 寫入整字，來源為 a0，位置 8(sp)
    mv a1,a0  # 將 a0 複製到 a1
    call quiz_mulq15  # 呼叫 quiz_mulq15，以 ra 保存返回位址
    sw a0,4(sp)  # 寫入整字，來源為 a0，位置 4(sp)
    li a1,2269  # 將常數 2269 載入 a1
    call quiz_mulq15  # 呼叫 quiz_mulq15，以 ra 保存返回位址
    li t0,20922  # 將常數 20922 載入 t0
    sub a1,t0,a0  # t0 減去 a0，結果存入 a1
    lw a0,4(sp)  # 讀取整字到 a0，位置 4(sp)
    call quiz_mulq15  # 呼叫 quiz_mulq15，以 ra 保存返回位址
    li t0,51421  # 將常數 51421 載入 t0
    sub a1,t0,a0  # t0 減去 a0，結果存入 a1
    lw a0,8(sp)  # 讀取整字到 a0，位置 8(sp)
    lw ra,12(sp)  # 讀取整字到 ra，位置 12(sp)
    addi sp,sp,16  # 釋放堆疊空間
    tail quiz_mulq15  # 尾呼叫 quiz_mulq15，沿用原返回位址
    .size quiz_sinq, .-quiz_sinq

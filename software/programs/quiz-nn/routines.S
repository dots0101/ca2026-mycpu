// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1  # 函式入口
    # 1197 = 9 × 133，133 = 128 + 4 + 1，每一步用移位加法。
    slli t0,a0,3  # a0 左移 3，結果存入 t0
    add t0,t0,a0  # t0 加上 a0，結果存入 t0
    slli t1,t0,7  # t0 左移 7，結果存入 t1
    slli t2,t0,2  # t0 左移 2，結果存入 t2
    add t0,t0,t1  # t0 加上 t1，結果存入 t0
    add t0,t0,t2  # t0 加上 t2，結果存入 t0
    add a0,t0,a1  # t0 加上 a1，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0  # 函式入口
    # 元素長 130 位元組，所以位移是 i 左移七位再加上兩倍 i。
    lui t0,%hi(quiz_states)  # 將 %hi(quiz_states) 放到 t0 的高 20 位
    addi t0,t0,%lo(quiz_states)  # t0 加上 %lo(quiz_states)，結果存入 t0
    slli t1,a0,7  # a0 左移 7，結果存入 t1
    slli a0,a0,1  # a0 左移 1，結果存入 a0
    add a0,a0,t1  # a0 加上 t1，結果存入 a0
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)  # 函式入口
    # 偶數索引保證對齊。32 個 word 加最後半字，不能覆蓋下一個元素。
    lui t0,%hi(quiz_states)  # 將 %hi(quiz_states) 放到 t0 的高 20 位
    addi t0,t0,%lo(quiz_states)  # t0 加上 %lo(quiz_states)，結果存入 t0
    slli t1,a0,7  # a0 左移 7，結果存入 t1
    slli a0,a0,1  # a0 左移 1，結果存入 a0
    add a0,a0,t1  # a0 加上 t1，結果存入 a0
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    slli t1,a1,7  # a1 左移 7，結果存入 t1
    slli a1,a1,1  # a1 左移 1，結果存入 a1
    add a1,a1,t1  # a1 加上 t1，結果存入 a1
    add a1,a1,t0  # a1 加上 t0，結果存入 a1
    lw t2,0(a1)  # 讀取整字到 t2，位置 0(a1)
    sw t2,0(a0)  # 寫入整字，來源為 t2，位置 0(a0)
    lw t2,4(a1)  # 讀取整字到 t2，位置 4(a1)
    sw t2,4(a0)  # 寫入整字，來源為 t2，位置 4(a0)
    lw t2,8(a1)  # 讀取整字到 t2，位置 8(a1)
    sw t2,8(a0)  # 寫入整字，來源為 t2，位置 8(a0)
    lw t2,12(a1)  # 讀取整字到 t2，位置 12(a1)
    sw t2,12(a0)  # 寫入整字，來源為 t2，位置 12(a0)
    lw t2,16(a1)  # 讀取整字到 t2，位置 16(a1)
    sw t2,16(a0)  # 寫入整字，來源為 t2，位置 16(a0)
    lw t2,20(a1)  # 讀取整字到 t2，位置 20(a1)
    sw t2,20(a0)  # 寫入整字，來源為 t2，位置 20(a0)
    lw t2,24(a1)  # 讀取整字到 t2，位置 24(a1)
    sw t2,24(a0)  # 寫入整字，來源為 t2，位置 24(a0)
    lw t2,28(a1)  # 讀取整字到 t2，位置 28(a1)
    sw t2,28(a0)  # 寫入整字，來源為 t2，位置 28(a0)
    lw t2,32(a1)  # 讀取整字到 t2，位置 32(a1)
    sw t2,32(a0)  # 寫入整字，來源為 t2，位置 32(a0)
    lw t2,36(a1)  # 讀取整字到 t2，位置 36(a1)
    sw t2,36(a0)  # 寫入整字，來源為 t2，位置 36(a0)
    lw t2,40(a1)  # 讀取整字到 t2，位置 40(a1)
    sw t2,40(a0)  # 寫入整字，來源為 t2，位置 40(a0)
    lw t2,44(a1)  # 讀取整字到 t2，位置 44(a1)
    sw t2,44(a0)  # 寫入整字，來源為 t2，位置 44(a0)
    lw t2,48(a1)  # 讀取整字到 t2，位置 48(a1)
    sw t2,48(a0)  # 寫入整字，來源為 t2，位置 48(a0)
    lw t2,52(a1)  # 讀取整字到 t2，位置 52(a1)
    sw t2,52(a0)  # 寫入整字，來源為 t2，位置 52(a0)
    lw t2,56(a1)  # 讀取整字到 t2，位置 56(a1)
    sw t2,56(a0)  # 寫入整字，來源為 t2，位置 56(a0)
    lw t2,60(a1)  # 讀取整字到 t2，位置 60(a1)
    sw t2,60(a0)  # 寫入整字，來源為 t2，位置 60(a0)
    lw t2,64(a1)  # 讀取整字到 t2，位置 64(a1)
    sw t2,64(a0)  # 寫入整字，來源為 t2，位置 64(a0)
    lw t2,68(a1)  # 讀取整字到 t2，位置 68(a1)
    sw t2,68(a0)  # 寫入整字，來源為 t2，位置 68(a0)
    lw t2,72(a1)  # 讀取整字到 t2，位置 72(a1)
    sw t2,72(a0)  # 寫入整字，來源為 t2，位置 72(a0)
    lw t2,76(a1)  # 讀取整字到 t2，位置 76(a1)
    sw t2,76(a0)  # 寫入整字，來源為 t2，位置 76(a0)
    lw t2,80(a1)  # 讀取整字到 t2，位置 80(a1)
    sw t2,80(a0)  # 寫入整字，來源為 t2，位置 80(a0)
    lw t2,84(a1)  # 讀取整字到 t2，位置 84(a1)
    sw t2,84(a0)  # 寫入整字，來源為 t2，位置 84(a0)
    lw t2,88(a1)  # 讀取整字到 t2，位置 88(a1)
    sw t2,88(a0)  # 寫入整字，來源為 t2，位置 88(a0)
    lw t2,92(a1)  # 讀取整字到 t2，位置 92(a1)
    sw t2,92(a0)  # 寫入整字，來源為 t2，位置 92(a0)
    lw t2,96(a1)  # 讀取整字到 t2，位置 96(a1)
    sw t2,96(a0)  # 寫入整字，來源為 t2，位置 96(a0)
    lw t2,100(a1)  # 讀取整字到 t2，位置 100(a1)
    sw t2,100(a0)  # 寫入整字，來源為 t2，位置 100(a0)
    lw t2,104(a1)  # 讀取整字到 t2，位置 104(a1)
    sw t2,104(a0)  # 寫入整字，來源為 t2，位置 104(a0)
    lw t2,108(a1)  # 讀取整字到 t2，位置 108(a1)
    sw t2,108(a0)  # 寫入整字，來源為 t2，位置 108(a0)
    lw t2,112(a1)  # 讀取整字到 t2，位置 112(a1)
    sw t2,112(a0)  # 寫入整字，來源為 t2，位置 112(a0)
    lw t2,116(a1)  # 讀取整字到 t2，位置 116(a1)
    sw t2,116(a0)  # 寫入整字，來源為 t2，位置 116(a0)
    lw t2,120(a1)  # 讀取整字到 t2，位置 120(a1)
    sw t2,120(a0)  # 寫入整字，來源為 t2，位置 120(a0)
    lw t2,124(a1)  # 讀取整字到 t2，位置 124(a1)
    sw t2,124(a0)  # 寫入整字，來源為 t2，位置 124(a0)
    lh t2,128(a1)  # 讀取半字並符號延伸到 t2，位置 128(a1)
    sh t2,128(a0)  # 寫入低 16 位，來源為 t2，位置 128(a0)
    ret  # 返回呼叫端
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096  # 函式入口
    # 把乘數符號轉移給被乘數，乘數歸零即停止。
    bgez a1,3f  # a1 非負 時跳至 3f
    neg a1,a1  # 將 a1 取二補數後存入 a1
    neg a0,a0  # 將 a0 取二補數後存入 a0
3:  # 區域跳轉目標 3
    li t0,0  # 將常數 0 載入 t0
1:  # 區域跳轉目標 1
    andi t1,a1,1  # a1 以遮罩保留位元 1，結果存入 t1
    beqz t1,2f  # t1 為零 時跳至 2f
    add t0,t0,a0  # t0 加上 a0，結果存入 t0
2:  # 區域跳轉目標 2
    srli a1,a1,1  # a1 邏輯右移並補零，位數 1，結果存入 a1
    slli a0,a0,1  # a0 左移 1，結果存入 a0
    bnez a1,1b  # a1 非零 時跳至 1b
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1  # 函式入口
    # 每層先把加權值限幅，再用高位選相鄰表格項、低十位線性插值。最後才把累加值移回 Q4.12。
    addi sp,sp,-32  # 配置堆疊空間
    sw ra,28(sp)  # 寫入整字，來源為 ra，位置 28(sp)
    sw s0,24(sp)  # 寫入整字，來源為 s0，位置 24(sp)
    sw s1,20(sp)  # 寫入整字，來源為 s1，位置 20(sp)
    sw s2,16(sp)  # 寫入整字，來源為 s2，位置 16(sp)
    sw s3,12(sp)  # 寫入整字，來源為 s3，位置 12(sp)
    sw s4,8(sp)  # 寫入整字，來源為 s4，位置 8(sp)
    mv s0,a0  # 將 a0 複製到 s0
    mv s1,a1  # 將 a1 複製到 s1
    li s2,0  # 將常數 0 載入 s2
    lh s3,48(s1)  # 讀取半字並符號延伸到 s3，位置 48(s1)
    slli s3,s3,12  # s3 左移 12，結果存入 s3
1:  # 區域跳轉目標 1
    add s4,s1,s2  # s1 加上 s2，結果存入 s4
    lh a0,0(s4)  # 讀取半字並符號延伸到 a0，位置 0(s4)
    mv a1,s0  # 將 s0 複製到 a1
    call quiz_mul16  # 呼叫 quiz_mul16，以 ra 保存返回位址
    srai a0,a0,12  # a0 算術右移並保留符號，位數 12，結果存入 a0
    lh t0,16(s4)  # 讀取半字並符號延伸到 t0，位置 16(s4)
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    li t0,16384  # 將常數 16384 載入 t0
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    bgez a0,2f  # a0 非負 時跳至 2f
    li a0,0  # 將常數 0 載入 a0
2:  # 區域跳轉目標 2
    li t0,32767  # 將常數 32767 載入 t0
    ble a0,t0,3f  # a0 小於等於 t0 時跳至 3f
    mv a0,t0  # 將 t0 複製到 a0
3:  # 區域跳轉目標 3
    srli t0,a0,10  # a0 邏輯右移並補零，位數 10，結果存入 t0
    slli t0,t0,1  # t0 左移 1，結果存入 t0
    add t0,t0,s1  # t0 加上 s1，結果存入 t0
    andi a1,a0,1023  # a0 以遮罩保留位元 1023，結果存入 a1
    lh t1,50(t0)  # 讀取半字並符號延伸到 t1，位置 50(t0)
    sw t1,4(sp)  # 寫入整字，來源為 t1，位置 4(sp)
    lh a0,52(t0)  # 讀取半字並符號延伸到 a0，位置 52(t0)
    sub a0,a0,t1  # a0 減去 t1，結果存入 a0
    call quiz_mul16  # 呼叫 quiz_mul16，以 ra 保存返回位址
    srai a0,a0,10  # a0 算術右移並保留符號，位數 10，結果存入 a0
    lw t1,4(sp)  # 讀取整字到 t1，位置 4(sp)
    add a1,a0,t1  # a0 加上 t1，結果存入 a1
    lh a0,32(s4)  # 讀取半字並符號延伸到 a0，位置 32(s4)
    call quiz_mul16  # 呼叫 quiz_mul16，以 ra 保存返回位址
    add s3,s3,a0  # s3 加上 a0，結果存入 s3
    addi s2,s2,2  # s2 加上 2，結果存入 s2
    li t0,16  # 將常數 16 載入 t0
    blt s2,t0,1b  # s2 小於 t0 時跳至 1b
    srai a0,s3,12  # s3 算術右移並保留符號，位數 12，結果存入 a0
    lw ra,28(sp)  # 讀取整字到 ra，位置 28(sp)
    lw s0,24(sp)  # 讀取整字到 s0，位置 24(sp)
    lw s1,20(sp)  # 讀取整字到 s1，位置 20(sp)
    lw s2,16(sp)  # 讀取整字到 s2，位置 16(sp)
    lw s3,12(sp)  # 讀取整字到 s3，位置 12(sp)
    lw s4,8(sp)  # 讀取整字到 s4，位置 8(sp)
    addi sp,sp,32  # 釋放堆疊空間
    ret  # 返回呼叫端
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1  # 函式入口
    # 每層保留自己的回傳位址與 x XOR n，遞迴返回時加回。
    bnez a0,1f  # a0 非零 時跳至 1f
    mv a0,a1  # 將 a1 複製到 a0
    ret  # 返回呼叫端
1:  # 區域跳轉目標 1
    addi sp,sp,-16  # 配置堆疊空間
    sw ra,12(sp)  # 寫入整字，來源為 ra，位置 12(sp)
    xor t0,a0,a1  # a0 逐位 XOR a1，結果存入 t0
    sw t0,8(sp)  # 寫入整字，來源為 t0，位置 8(sp)
    addi a0,a0,-1  # a0 加上 -1，結果存入 a0
    call quiz_dfs  # 呼叫 quiz_dfs，以 ra 保存返回位址
    lw t0,8(sp)  # 讀取整字到 t0，位置 8(sp)
    lw ra,12(sp)  # 讀取整字到 ra，位置 12(sp)
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    addi sp,sp,16  # 釋放堆疊空間
    ret  # 返回呼叫端
    .size quiz_dfs, .-quiz_dfs

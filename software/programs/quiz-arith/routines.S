// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1  # 函式入口
    # 逐位看乘數，位元為一就加上相應的二次方倍數。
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
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero  # 函式入口
    # 乘積加 16384 再右移。負數少加一，讓剛好一半時往遠離零的方向取整。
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
    srai t1,t0,31  # t0 算術右移並保留符號，位數 31，結果存入 t1
    li t2,16384  # 將常數 16384 載入 t2
    add t0,t0,t1  # t0 加上 t1，結果存入 t0
    add t0,t0,t2  # t0 加上 t2，結果存入 t0
    srai a0,t0,15  # t0 算術右移並保留符號，位數 15，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)  # 函式入口
    # 逐位長除。a0 高端依次送入餘數，低端逐步填入商。
    li t0,0  # 將常數 0 載入 t0
    li t1,32  # 將常數 32 載入 t1
1:  # 區域跳轉目標 1
    srli t2,a0,31  # a0 邏輯右移並補零，位數 31，結果存入 t2
    slli t0,t0,1  # t0 左移 1，結果存入 t0
    or t0,t0,t2  # t0 逐位 OR t2，結果存入 t0
    slli a0,a0,1  # a0 左移 1，結果存入 a0
    bltu t0,a1,2f  # t0 無號小於 a1 時跳至 2f
    sub t0,t0,a1  # t0 減去 a1，結果存入 t0
    ori a0,a0,1  # a0 設置位元 1，結果存入 a0
2:  # 區域跳轉目標 2
    addi t1,t1,-1  # t1 加上 -1，結果存入 t1
    bnez t1,1b  # t1 非零 時跳至 1b
    mv a1,t0  # 將 t0 複製到 a1
    ret  # 返回呼叫端
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0  # 函式入口
    # 從最高的四次方倍率開始逐位試根，每輪消耗兩個輸入位元，剩下的就是餘數。
    li t0,0  # 將常數 0 載入 t0
    li t1,0x40000000  # 將常數 0x40000000 載入 t1
1:  # 區域跳轉目標 1
    add t2,t0,t1  # t0 加上 t1，結果存入 t2
    srli t0,t0,1  # t0 邏輯右移並補零，位數 1，結果存入 t0
    bltu a0,t2,2f  # a0 無號小於 t2 時跳至 2f
    sub a0,a0,t2  # a0 減去 t2，結果存入 a0
    add t0,t0,t1  # t0 加上 t1，結果存入 t0
2:  # 區域跳轉目標 2
    srli t1,t1,2  # t1 邏輯右移並補零，位數 2，結果存入 t1
    bnez t1,1b  # t1 非零 時跳至 1b
    mv a1,a0  # 將 a0 複製到 a1
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)  # 函式入口
    # 比較結果取負成全零或全一遮罩，只翻轉兩數不同的位元。
    slt t0,a1,a0  # a1 有號比較是否小於 a0，結果存入 t0
    neg t0,t0  # 將 t0 取二補數後存入 t0
    xor t1,a0,a1  # a0 逐位 XOR a1，結果存入 t1
    and t1,t1,t0  # t1 逐位 AND t0，結果存入 t1
    xor a0,a0,t1  # a0 逐位 XOR t1，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)  # 函式入口
    # 非零輸入依次測高 16、8、4、2、1 位，每次排除一半。
    li t0,0  # 將常數 0 載入 t0
    srli t1,a0,16  # a0 邏輯右移並補零，位數 16，結果存入 t1
    bnez t1,1f  # t1 非零 時跳至 1f
    addi t0,t0,16  # t0 加上 16，結果存入 t0
    slli a0,a0,16  # a0 左移 16，結果存入 a0
1:  # 區域跳轉目標 1
    srli t1,a0,24  # a0 邏輯右移並補零，位數 24，結果存入 t1
    bnez t1,1f  # t1 非零 時跳至 1f
    addi t0,t0,8  # t0 加上 8，結果存入 t0
    slli a0,a0,8  # a0 左移 8，結果存入 a0
1:  # 區域跳轉目標 1
    srli t1,a0,28  # a0 邏輯右移並補零，位數 28，結果存入 t1
    bnez t1,1f  # t1 非零 時跳至 1f
    addi t0,t0,4  # t0 加上 4，結果存入 t0
    slli a0,a0,4  # a0 左移 4，結果存入 a0
1:  # 區域跳轉目標 1
    srli t1,a0,30  # a0 邏輯右移並補零，位數 30，結果存入 t1
    bnez t1,1f  # t1 非零 時跳至 1f
    addi t0,t0,2  # t0 加上 2，結果存入 t0
    slli a0,a0,2  # a0 左移 2，結果存入 a0
1:  # 區域跳轉目標 1
    srli a0,a0,31  # a0 邏輯右移並補零，位數 31，結果存入 a0
    xori a0,a0,1  # a0 依遮罩翻轉位元 1，結果存入 a0
    add a0,a0,t0  # a0 加上 t0，結果存入 a0
    ret  # 返回呼叫端
    .size quiz_clz5, .-quiz_clz5

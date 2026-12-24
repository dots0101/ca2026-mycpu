// SPDX-License-Identifier: MIT
// quiz-enc: write the instruction builders of Problem A of the quiz here, in RV32I
// assembly. The contracts are in quiz-enc.h; the checks in main.c say what each
// routine must return, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); the arguments are in a0, a1, ... and the word comes back in a0; s0 to
// s11 and sp must come back as they were; a routine may call another one of this file.
// Every routine below returns zero, so every check fails until you replace it.

    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:                      # a0 = opcode, a1 = funct3, a2 = rd, a3 = rs1, a4 = imm (12 bits)  # 函式入口
    # 暫存器與 funct3 各就定位，立即數左移 20 自動截成 12 位。
    mv t0,a0  # 將 a0 複製到 t0
    slli t1,a1,12  # a1 左移 12，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a2,7  # a2 左移 7，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    andi t1,a3,31  # a3 以遮罩保留位元 31，結果存入 t1
    slli t1,t1,15  # t1 左移 15，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a4,20  # a4 左移 20，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = imm (-2048 to 2047)  # 函式入口
    # store 不寫 rd，原本的 rd 欄位改放立即數低五位。
    li t0,35  # 將常數 35 載入 t0
    slli t1,a0,12  # a0 左移 12，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a1,15  # a1 左移 15，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a2,20  # a2 左移 20，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    andi t1,a3,31  # a3 以遮罩保留位元 31，結果存入 t1
    slli t1,t1,7  # t1 左移 7，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a3,5  # a3 邏輯右移並補零，位數 5，結果存入 t1
    slli t1,t1,25  # t1 左移 25，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0 = funct3, a1 = rs1, a2 = rs2, a3 = off (even, -4096 to 4094)  # 函式入口
    # 位移是偶數，省下 bit 0。bit 11 放在指令 bit 7，bit 12 是符號。
    li t0,99  # 將常數 99 載入 t0
    slli t1,a0,12  # a0 左移 12，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a1,15  # a1 左移 15，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a2,20  # a2 左移 20，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a3,11  # a3 邏輯右移並補零，位數 11，結果存入 t1
    andi t1,t1,1  # t1 以遮罩保留位元 1，結果存入 t1
    slli t1,t1,7  # t1 左移 7，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a3,1  # a3 邏輯右移並補零，位數 1，結果存入 t1
    andi t1,t1,15  # t1 以遮罩保留位元 15，結果存入 t1
    slli t1,t1,8  # t1 左移 8，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a3,5  # a3 邏輯右移並補零，位數 5，結果存入 t1
    andi t1,t1,63  # t1 以遮罩保留位元 63，結果存入 t1
    slli t1,t1,25  # t1 左移 25，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a3,12  # a3 邏輯右移並補零，位數 12，結果存入 t1
    slli t1,t1,31  # t1 左移 31，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0 = rd, a1 = off (even, -1048576 to 1048574)  # 函式入口
    # JAL 有 rd，偏移分成四段，最高位是原偏移 bit 20。
    li t0,111  # 將常數 111 載入 t0
    slli t1,a0,7  # a0 左移 7，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a1,12  # a1 邏輯右移並補零，位數 12，結果存入 t1
    andi t1,t1,255  # t1 以遮罩保留位元 255，結果存入 t1
    slli t1,t1,12  # t1 左移 12，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a1,11  # a1 邏輯右移並補零，位數 11，結果存入 t1
    andi t1,t1,1  # t1 以遮罩保留位元 1，結果存入 t1
    slli t1,t1,20  # t1 左移 20，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a1,1  # a1 邏輯右移並補零，位數 1，結果存入 t1
    andi t1,t1,1023  # t1 以遮罩保留位元 1023，結果存入 t1
    slli t1,t1,21  # t1 左移 21，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    srli t1,a1,20  # a1 邏輯右移並補零，位數 20，結果存入 t1
    slli t1,t1,31  # t1 左移 31，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0 = opcode (lui 0x37, auipc 0x17), a1 = rd, a2 = imm20  # 函式入口
    # 上半部立即數直接放在第 31 到 12 位。
    mv t0,a0  # 將 a0 複製到 t0
    slli t1,a1,7  # a1 左移 7，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    slli t1,a2,12  # a2 左移 12，結果存入 t1
    or t0,t0,t1  # t0 逐位 OR t1，結果存入 t0
    mv a0,t0  # 將 t0 複製到 a0
    ret  # 返回呼叫端
    .size quiz_mk_u, .-quiz_mk_u

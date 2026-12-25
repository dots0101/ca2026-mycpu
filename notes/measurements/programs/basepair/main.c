#include <stdint.h>
static volatile uint32_t mem[2];
int main(void)
{
    // Form an aligned store address using the assigned instruction pair.
    uint32_t half = (uint32_t) &mem[0] >> 1;
    __asm__ volatile(
        "mv t1,%0\n\tli t0,16\n\t"
        "1: add a1,t1,t1\n\tsw t1,4(a1)\n\t"
        "addi t0,t0,-1\n\tbnez t0,1b"
        :
        : "r"(half)
        : "t0", "t1", "a1", "memory");
    return mem[1] != half;
}

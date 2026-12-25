### Q1 | Interrupted divisions

The first deadline was 0x613 = 1,555. The mtime read returned 55, so the first interruption occurred 1,500 ticks later. The first three interrupt records all have PC 0x8000024c, trap 0x80000007 and next PC 0x80000044. Cycles below start at zero and include the idle lines.

| mtimecmp reached | Interrupted instruction | Lost cycles | Wait after mret |
|---:|---|---:|---:|
|1555|DIVU at 0x8000024c|15|34|
|3094|DIVU at 0x8000024c|18|34|
|4633|DIVU at 0x8000024c|18|34|

The first interruption agrees with the iteration-34 estimate. The handler schedules from a fresh timer reading. Deadlines are 1,539 cycles apart here. Six interrupts hit the divide and two woke WFI. The 3,000 loop divisions explain 102,000 cycles as predicted. Across the whole program there are 3,030 waits of 34 cycles, including 30 outside the loop. The full difference is 140,634 − 34,551 = 106,083 = 3,030 × 34 + (15 + 5 × 18) + (1,485 + 1,465) + 8 trap cycles.

### Q2 | TICK_DIVISOR = 26

The estimate was about 314,000. The actual count was 316,163 cycles, 2,163 higher, with 237,214 retirements. Six periods take about 234,000 cycles including the checksum and polling. The two WFI idle spans total 38,968 + 38,953 = 77,921. The remaining 4,242 cycles beyond those two terms include startup, handler work, timer reprogramming and exit. The first deadline occurs after the checksum. The checksum is 88080046, the interrupt totals remain six plus two, and zero of eight land inside checksum. The counter test still gives 3,552 − 1,410 = 2,142 divider cycles. All 16 co-simulation cases passed. The golden model checks the observed interrupt events and instruction effects, so extra elapsed time alone does not create a mismatch.

### Q3 | Freezing counters

The branch at 0x80000108 targets 0x80000100 on 15 of 16 iterations. The measured event 2 count is 15. Both windows give events 1 through 8 of [544, 15, 0, 0, 0, 0, 0, 0]. The original window has 597 cycles and 53 retirements. Delaying the freeze across one independent addi gives 598 and 54. Both differences are exactly 16 × 34 = 544. Only event 1 contributes to the stall partition in this case.

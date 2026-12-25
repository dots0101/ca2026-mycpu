### Q1 | UART polling

Prediction: zero hardware stall cycles. With UART_DIVIDER=12 the strings program retired 48,847 instructions in 48,847 cycles, up 15,223 instructions from SimCtrl. Each 10-bit frame occupies 120 cycles on the wire. The polling instructions retire while transmission continues. At PC 0x80001354 the branch returned to 0x8000133c 1,777 times and fell through to TXDATA 232 times.

The first trace gives a second prediction of 48,847 − 7 × 1,777 = 36,408 cycles and retirements for divider 1. The run gave exactly 36,408 of each. The 2,784 instructions above SimCtrl are 12 per output character. Without the STATUS check a full FIFO can hold a store pending. The CPU must keep its request stable, route the selected response and retire the write only once, as in exercises 1.6, 1.7 and 1.10.

### Q2 | Stack outside a 2 MiB RAM

The prediction matched. The last instruction record was sw s1,20(sp) at 0x80000194, halt=5. At 820 cycles and 819 retired instructions the harness returned 69. Startup used the 4 MiB link address 0x80400000. The preceding addi left sp at 0x803fffe0, so the store targeted 0x803ffff4. No device decoded that address. DataBus returned an error, CPU halted with BadAddress and the harness returned 64 + 5. The failed record has mem=- because the store never committed.

Relinking for 2 MiB moved that store to 0x801ffff4. The same RAM model then reported sorted=1, checksum 0xbbb77bac, 31,237 cycles and 31,237 retirements.

### Q3 | Dhrystone counter windows

Both predictions matched. At 500 loops the perf counters were 244,583 cycles and 244,582 retirements. At 1,200 they were 586,883 and 586,882. The measured slope is (586,883 − 244,583)/700 = 489 cycles per loop, with intercept 83. The integer cycles/loop printout is 489 in both runs.

In the 500-loop trace the CYCLE and INSTRET low-word reads at 0x10001008 and 0x10001010 occur at zero-based record indices 11052 and 11092, then 255635 and 255674. The separation shrinks from 40 to 39. This accounts for the one-count difference. The whole run has equal counters at 276,699.

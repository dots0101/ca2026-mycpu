### Q1 | EarlyBranch at I_WAIT=1 and D_WAIT=4

The measured Dhrystone CPI rose from 1.323 to 2.922, below the predicted 3.091. The HPM window measured 710,099 cycles against 751,103 predicted. HPM7 matched 96,503 × 4 = 386,012. HPM2 remained 43,509 but HPM6 was 23,009. Redirects do not all expose a new wait. HPM5 also fell from 43,509 to 23,009, and HPM8 fell from 32 to 28. These differences account for the full shortfall of 20,500 + 20,500 + 4 = 41,004. HPM4 stayed at 35,000. The four-entry fetch queue exceeds the predicted three entries needed to sustain sequential fetches. The measured HPM6 is below the number of redirects, consistent with overlap.

### Q2 | ALU to store address

The add at 0x80000058 writes a1 and the store at 0x8000005c uses it as an address base. All 16 pairs on Stall have an idle 2 between them. On Forward and EarlyBranch the two records are adjacent in every pair. None of these pairs redirects. The loop branch is a separate instruction. The Stall trace holds the store in decode during cycles 70 and 71, releasing it at 72. Stage PCs alone do not indicate validity.

| cycle | decode_pc | decode_stall | execute_pc | memory_pc | writeback_pc |
|---|---|---|---|---|---|
| 69 | 0x80000058 | 0 | 0x80000058 | 0x80000054 | 0x0 |
| 70 | 0x8000005c | 1 | 0x80000058 | 0x80000058 | 0x0 |
| 71 | 0x8000005c | 1 | 0x8000005c | 0x80000058 | 0x0 |
| 72 | 0x8000005c | 0 | 0x8000005c | 0x8000005c | 0x0 |
| 73 | 0x80000060 | 0 | 0x8000005c | 0x8000005c | 0x0 |
| 74 | 0x80000064 | 1 | 0x80000060 | 0x8000005c | 0x0 |
| 75 | 0x80000064 | 1 | 0x80000064 | 0x80000060 | 0x0 |

### Q3 | Reading minstret

Over 128 iterations the measured window contains 1,026 retired instructions. Stall and Forward both cost 1,796 cycles (CPI 1.7505), compared with 1.75 predicted. EarlyBranch costs 1,669 cycles (CPI 1.6267), compared with 1.625 predicted. The 127 taken branches cost 254, 254 and 127 flush cycles respectively. All three record 516 other cycles, consistent with four per read plus four boundary cycles. Each CSR read waits for older work to drain and holds younger instructions until the CSR operation is safe. The dependent add is held even where normal forwarding is available. Event 4 is zero.

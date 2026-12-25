### Q1 | Bus cost on DureMark

The default benchmark completed 60 unique cases across three pipelines and two ISA builds. Every exit code was zero and every HPM stall partition balanced. The comparison uses rv32im_zicsr with 921,147 HPM retirements. The earlier Forward program test was separate from these two comparisons.

| Variant | T4 HPM cycles | T5 prediction | T5 measured | Measured minus predicted |
|---|---:|---:|---:|---:|
|Stall|1,610,768|2,082,936|2,060,871|−22,065|
|EarlyBranch|1,226,249|1,698,417|1,687,001|−11,416|

Both variants added exactly 142,033 fetch waits and 330,135 data waits. Stall recorded 383,438 dependency stalls instead of 405,503, accounting for all 22,065 cycles. Its flush and other counts stayed at 284,066 and 52. EarlyBranch kept 163,009 dependency stalls. Its flush count fell from 142,033 to 130,619 and other cycles from 60 to 58. The original model treated the new waits as independent. The event partition shows which earlier bubbles ceased to be counted separately.

### Q2 | DureMark at RAM_WAIT = 2

Forward measured 3,358,857 perf cycles for 921,133 instructions (CPI 3.646 versus 3.82 predicted). Its HPM window contains 3,359,280 cycles for 921,147 retirements. Relative to default Forward, HPM6 rose from 142,033 to 1,104,479 and HPM7 from 330,135 to 990,405. HPM4 and HPM5 stayed at 59,183 and 284,066. HPM8 fell from 52 to zero. The net increase is 962,446 + 660,270 − 52 = 1,622,664. The data estimate matched exactly. The simple throughput model overestimated exposed waiting by 160,395 cycles in the HPM window.

In the waveform AR accepts the fetch at cycle 100012 and R returns its data at 100015. The simultaneous response at 100012 belongs to the preceding request. The data load at 100013 receives its response at 100016. Instruction RREADY is tied high by Axi4LiteMaster.scala. It is shown as a constant in the table. Both ports operate concurrently.

| cycle | i_ar_addr | i_ar_valid | i_ar_ready | i_r_valid | i_r_ready |
|---|---|---|---|---|---|
| 100011 | 0x80000188 | 0 | 0 | 0 | 1 |
| 100012 | 0x8000018c | 1 | 1 | 1 | 1 |
| 100013 | 0x8000018c | 0 | 0 | 0 | 1 |
| 100014 | 0x8000018c | 0 | 0 | 0 | 1 |
| 100015 | 0x80000190 | 1 | 1 | 1 | 1 |
| 100016 | 0x80000190 | 0 | 0 | 0 | 1 |
| 100017 | 0x80000190 | 0 | 0 | 0 | 1 |

| cycle | ar_addr | ar_valid | ar_ready | r_valid | r_ready |
|---|---|---|---|---|---|
| 100012 | 0x80002bf0 | 0 | 1 | 1 | 1 |
| 100013 | 0x80002bf8 | 1 | 1 | 0 | 1 |
| 100014 | 0x80002bf8 | 0 | 0 | 0 | 1 |
| 100015 | 0x80002bf8 | 0 | 0 | 0 | 1 |
| 100016 | 0x80002bf8 | 0 | 1 | 1 | 1 |
| 100017 | 0x80002bf8 | 0 | 1 | 0 | 1 |
| 100018 | 0x80002bf8 | 0 | 1 | 0 | 1 |

### Q3 | PUTC versus RAM

Sixteen iterations of eight stores give 128 stores. Both windows retire 165 instructions. PUTC uses 470 cycles (3.672 per store including overhead) and RAM uses 342 (2.672). They share 30 flush, 15 instruction wait and four other cycles. The data waits are 256 and 128. Counting one issue cycle per store gives the predicted three versus two cycles in MEM. The crossbar routes 0x10001004 through MemPortSlave, adding one buffered step. At cycle 181 both address and data transfer. At 182 both request channels are idle and the response is pending. At 183 BVALID meets BREADY. The next store starts at 184.

| cycle | aw_addr | aw_valid | aw_ready | w_valid | w_ready | b_valid | b_ready |
|---|---|---|---|---|---|---|---|
| 180 | 0x803fffcc | 0 | 1 | 0 | 0 | 0 | 1 |
| 181 | 0x10001004 | 1 | 1 | 1 | 1 | 0 | 1 |
| 182 | 0x10001004 | 0 | 0 | 0 | 0 | 0 | 1 |
| 183 | 0x10001004 | 0 | 0 | 0 | 0 | 1 | 1 |
| 184 | 0x10001004 | 1 | 1 | 1 | 1 | 0 | 1 |
| 185 | 0x10001004 | 0 | 0 | 0 | 0 | 0 | 1 |
| 186 | 0x10001004 | 0 | 0 | 0 | 0 | 1 | 1 |

### Complete T5 benchmark

| Pipeline | ISA | Workload | Cycles | Retired | CPI |
|---|---|---|---|---|---|
| Stall | rv32i_zicsr | dhrystone | 592545 | 244520 | 2.423 |
| Stall | rv32i_zicsr | duremark | 4265194 | 1909832 | 2.233 |
| Stall | rv32i_zicsr | qrcode-table-L | 2220584 | 1071305 | 2.073 |
| Stall | rv32i_zicsr | qrcode-table-M | 2200430 | 1061124 | 2.074 |
| Stall | rv32i_zicsr | qrcode-table-Q | 3005499 | 1455942 | 2.064 |
| Stall | rv32i_zicsr | qrcode-table-H | 3869288 | 1881629 | 2.056 |
| Stall | rv32i_zicsr | qrcode-bitwise-L | 2350434 | 1136195 | 2.069 |
| Stall | rv32i_zicsr | qrcode-bitwise-M | 2414918 | 1170095 | 2.064 |
| Stall | rv32i_zicsr | qrcode-bitwise-Q | 3243625 | 1576474 | 2.058 |
| Stall | rv32i_zicsr | qrcode-bitwise-H | 4046511 | 1972502 | 2.051 |
| Stall | rv32im_zicsr | dhrystone | 588045 | 243020 | 2.420 |
| Stall | rv32im_zicsr | duremark | 2060586 | 921133 | 2.237 |
| Stall | rv32im_zicsr | qrcode-table-L | 1489058 | 630122 | 2.363 |
| Stall | rv32im_zicsr | qrcode-table-M | 1505529 | 637716 | 2.361 |
| Stall | rv32im_zicsr | qrcode-table-Q | 1966182 | 825486 | 2.382 |
| Stall | rv32im_zicsr | qrcode-table-H | 2448302 | 1023198 | 2.393 |
| Stall | rv32im_zicsr | qrcode-bitwise-L | 1618911 | 695003 | 2.329 |
| Stall | rv32im_zicsr | qrcode-bitwise-M | 1720020 | 746678 | 2.304 |
| Stall | rv32im_zicsr | qrcode-bitwise-Q | 2204319 | 946013 | 2.330 |
| Stall | rv32im_zicsr | qrcode-bitwise-H | 2625553 | 1114075 | 2.357 |
| Forward | rv32i_zicsr | dhrystone | 483045 | 244520 | 1.975 |
| Forward | rv32i_zicsr | duremark | 3491741 | 1909832 | 1.828 |
| Forward | rv32i_zicsr | qrcode-table-L | 1820626 | 1071305 | 1.699 |
| Forward | rv32i_zicsr | qrcode-table-M | 1801894 | 1061124 | 1.698 |
| Forward | rv32i_zicsr | qrcode-table-Q | 2473953 | 1455942 | 1.699 |
| Forward | rv32i_zicsr | qrcode-table-H | 3195015 | 1881629 | 1.698 |
| Forward | rv32i_zicsr | qrcode-bitwise-L | 1911762 | 1136195 | 1.683 |
| Forward | rv32i_zicsr | qrcode-bitwise-M | 1954786 | 1170095 | 1.671 |
| Forward | rv32i_zicsr | qrcode-bitwise-Q | 2643367 | 1576474 | 1.677 |
| Forward | rv32i_zicsr | qrcode-bitwise-H | 3320342 | 1972502 | 1.683 |
| Forward | rv32im_zicsr | dhrystone | 481545 | 243020 | 1.982 |
| Forward | rv32im_zicsr | duremark | 1736373 | 921133 | 1.885 |
| Forward | rv32im_zicsr | qrcode-table-L | 1145968 | 630122 | 1.819 |
| Forward | rv32im_zicsr | qrcode-table-M | 1158504 | 637716 | 1.817 |
| Forward | rv32im_zicsr | qrcode-table-Q | 1513644 | 825486 | 1.834 |
| Forward | rv32im_zicsr | qrcode-table-H | 1882096 | 1023198 | 1.839 |
| Forward | rv32im_zicsr | qrcode-bitwise-L | 1237076 | 695003 | 1.780 |
| Forward | rv32im_zicsr | qrcode-bitwise-M | 1311368 | 746678 | 1.756 |
| Forward | rv32im_zicsr | qrcode-bitwise-Q | 1683035 | 946013 | 1.779 |
| Forward | rv32im_zicsr | qrcode-bitwise-H | 2007411 | 1114075 | 1.802 |
| EarlyBranch | rv32i_zicsr | dhrystone | 442542 | 244520 | 1.810 |
| EarlyBranch | rv32i_zicsr | duremark | 3353664 | 1909832 | 1.756 |
| EarlyBranch | rv32i_zicsr | qrcode-table-L | 1683218 | 1071305 | 1.571 |
| EarlyBranch | rv32i_zicsr | qrcode-table-M | 1668093 | 1061124 | 1.572 |
| EarlyBranch | rv32i_zicsr | qrcode-table-Q | 2282851 | 1455942 | 1.568 |
| EarlyBranch | rv32i_zicsr | qrcode-table-H | 2942240 | 1881629 | 1.564 |
| EarlyBranch | rv32i_zicsr | qrcode-bitwise-L | 1763532 | 1136195 | 1.552 |
| EarlyBranch | rv32i_zicsr | qrcode-bitwise-M | 1802881 | 1170095 | 1.541 |
| EarlyBranch | rv32i_zicsr | qrcode-bitwise-Q | 2432276 | 1576474 | 1.543 |
| EarlyBranch | rv32i_zicsr | qrcode-bitwise-H | 3053224 | 1972502 | 1.548 |
| EarlyBranch | rv32im_zicsr | dhrystone | 441042 | 243020 | 1.815 |
| EarlyBranch | rv32im_zicsr | duremark | 1686780 | 921133 | 1.831 |
| EarlyBranch | rv32im_zicsr | qrcode-table-L | 1117811 | 630122 | 1.774 |
| EarlyBranch | rv32im_zicsr | qrcode-table-M | 1130118 | 637716 | 1.772 |
| EarlyBranch | rv32im_zicsr | qrcode-table-Q | 1478932 | 825486 | 1.792 |
| EarlyBranch | rv32im_zicsr | qrcode-table-H | 1842356 | 1023198 | 1.801 |
| EarlyBranch | rv32im_zicsr | qrcode-bitwise-L | 1198092 | 695003 | 1.724 |
| EarlyBranch | rv32im_zicsr | qrcode-bitwise-M | 1264873 | 746678 | 1.694 |
| EarlyBranch | rv32im_zicsr | qrcode-bitwise-Q | 1628329 | 946013 | 1.721 |
| EarlyBranch | rv32im_zicsr | qrcode-bitwise-H | 1953323 | 1114075 | 1.753 |

# V6 작업 지침: 2단 파이프라인 (IF/EX) (새 세션은 이 파일부터 끝까지 읽을 것)

이 파일은 V6의 **인수인계 문서이자 진행 기록**이다. 이전 대화가 없어도 여기만 읽으면 이어갈 수 있게 썼다. 사용자와는 **반말**로 대화한다.
- 기준 계획서: `V2/docs/MCU_계획서_V번호수정본.docx`. 남은 작업 순서는 사용자가 채팅에 첨부한 `남은작업_가이드.docx`를 따랐다 (V5 sweep → 통제 sweep 보류 → V6 2단 파이프라인).
- 바로 이전 버전(비교 기준) 상세: `V5/README.md`.
- 루트 `CLAUDE.md`의 진행 방식(가이드 우선, 시킨 것만 한다)을 그대로 따른다. `CLAUDE.md`의 버전 표는 아직 V5 기준이다 (V6를 "SPI FIFO, 후순위"로 적고 있음). 갱신은 사용자 요청 시에 한다.

---

## 1. 프로젝트 한 줄 요약
자작 MIPS MCU(명령어 ROM 256 word, 데이터 RAM 32 word(FF 배열, word별 ICG), APB 브리지, UART(FIFO), SPI master/slave)를 GPDK045로 RTL부터 GDS까지 구현하고, **버전마다 한 가지만 바꿔** PPA 변화를 측정/해석하는 포트폴리오다.
- 도구: Genus 22.17, Conformal, Innovus 22.17, Tempus 22.17, Xcelium 22.03(xrun). **사용자가 학교 서버에서 직접 실행**한다. 이 클라우드 환경에는 EDA 툴이 없다 (iverilog만 가능).

## 2. 버전과 폴더
| 폴더 | 내용 | git 태그 |
|---|---|---|
| `V1` | 패드 포함 완성본 | `v1-pad` |
| `V2` | 패드 없는 코어 단독 기준선 | `v2-core` |
| `V3` | 가산기 구조 교체(Kogge-Stone) | `v3` |
| `V4` | 주소 디코드 레지스터화 (V3 기반) | `v4` (사용자 로컬) |
| `V5` | 데이터 RAM clock gating, 수동 ICG (V4 기반) | `v5` (예정) |
| **`V6`** | **2단 파이프라인 IF/EX (V5 기반)** | `v6` (예정) |

V6 폴더: `TOP/1_RTL`, `2_SIM`(1_FUNCTION, 2_PRE, 3_POST, 4_TESTBENCH), `3_SYN`, `5_PNR`. **`4_EC`는 아직 없다** (EC 보류, 8장).

## 3. V6 범위와 결정 사항
- **변경 하나: CPU(`sccpu`)를 단일 사이클에서 2단 파이프라인(IF/EX)으로.** 명령어 fetch(PC → ROM)를 IR 레지스터 앞 단계로 분리한다. RAM ICG(V5)를 포함한 나머지 블록은 V5와 같다.
- **분기 처리: NOP flush (사용자 결정).** 분기/점프는 EX에서 판정하고, 성립하면 IF에서 가져온 명령 대신 NOP(32'h0)을 IR에 넣는다. 성립한 분기/점프마다 1클럭 손해, delay slot 없음.
- **레지스터 읽기와 쓰기가 모두 EX에 있어 데이터 hazard가 없다.** forwarding, hazard 검출 로직 없음.
- **stall:** APB stall(`i_stall`)은 `r_pc`, `r_ir`, `r_pc_ex`, 레지스터 파일을 함께 멈춘다.
- **불가피한 변경 (새 기능을 위해 생김, 기록):**
  - `mcu_top.v`: 주소 디코드의 lw 판정을 ROM 출력(`inst`, 이제 IF 명령)에서 EX 명령(`sccpu.o_is_lw`)으로 바꿈.
  - 테스트벤치: 종료 조건과 최종 pc 검사를 EX PC(`r_pc_ex`) 기준으로 (8장).
- **합성 결과 FF +295를 그대로 기록한다 (사용자 결정, 2026-12-08).** 원인은 7.1. 상수 FF 최적화를 억지로 되살리면 두 번째 변경이 되므로 하지 않고, 통제 sweep(상수 FF 최적화를 모든 버전에서 끈 비교)으로 분리해 본다.

### 기대 효과 (결과 후 정리, 사전에 고정한 가설이 아님)
| 항목 | 기대 | 결과 |
|---|---|---|
| 임계 경로 | ROM fetch가 빠져 짧아진다 | 시작점이 `r_pc`(ROM 앞) → `r_ir`로 바뀌었다. ROM 구간(V5 약 1.2 ns)은 빠졌지만 EX에 ALU → APB 디코드 → 쓰기 mux가 남아, 10 ns slack은 +0.245 ns(0.625 → 0.870)만 늘었다 (7.5). **최소 주기 4.22 → 3.57 ns(−15.4%)**, 실행 시간 3,612 → 3,095 ns(−14.3%) (7.7) |
| CPI | 분기 손해만큼 클럭 수 증가 | 856 → 867 클럭(+1.3%). 종료 8,785 → 8,895 ns (7.2) |
| 면적/전력 | IR, EX PC FF만큼 소폭 증가 | 10 ns에서는 **셀 면적 +24.5%, 정적 전력 +44.6%.** 예상보다 큰 증가의 주원인은 레지스터 파일 상수 FF 최적화 소실(7.1). 각자 최소 주기에서는 면적 −0.2%(같음), Sequential +37 = IR 29 + EX PC 8로 기대대로다 (7.7) |

## 4. V5 CPU 구조 (바꾸기 전)
- 단일 사이클: `r_pc` → `scinstmem`(조합 ROM) → `i_inst`를 바로 디코드 → 레지스터 읽기 → ALU → 메모리/APB → 레지스터 쓰기와 다음 PC가 한 클럭.
- `mcu_top.v`: `assign w_is_lw = (inst[31:26] == 6'h23);` (ROM 출력으로 lw 판정).
- V5 10 ns 합성 최악 경로: `r_pc_reg_5` → ROM → 디코드 → 가산기 → 주소 비교 → 읽기 mux → `r_regs`.

## 5. 변경 내용 (V5 대비)

### 5.1 RTL: `1_RTL/sccpu.v`, `1_RTL/mcu_top.v` (커밋 `0678d06`)
```verilog
// sccpu.v
reg  [31:0] r_ir;     // [V6] EX 명령
reg  [31:0] r_pc_ex;  // [V6] EX 명령의 PC

assign w_op = r_ir[31:26]; ... assign w_jaddr = r_ir[25:0];     // 디코드는 IR에서
assign o_is_lw     = w_lw;
assign w_p4        = r_pc + 32'd4;                              // IF 순차 fetch
assign w_p4_ex     = r_pc_ex + 32'd4;                           // 분기 기준, jal link
assign w_br_target = w_p4_ex + {{14{w_imm[15]}}, w_imm, 2'b00};
assign w_redirect  = w_jr | w_j | w_jal | w_take_br;
assign w_target    = w_jr ? w_qa : (w_j | w_jal) ? {w_p4_ex[31:28], w_jaddr, 2'b00} : w_br_target;
assign w_npc       = w_redirect ? w_target : w_p4;
assign w_wd        = w_jal ? w_p4_ex : (w_lw ? i_memout : r_alu);

// reset: r_pc <= 0; r_ir <= 0 (NOP); r_pc_ex <= 0; regs <= 0
// !i_stall: r_pc <= w_npc; r_ir <= w_redirect ? 32'd0 : i_inst; r_pc_ex <= r_pc; 레지스터 쓰기
```
- `mcu_top.v`: `assign w_is_lw = (inst[31:26] == 6'h23);` 삭제, `uut1`에 `.o_is_lw(w_is_lw)` 추가.
- 나머지 RTL 파일은 V5와 같다 (`diff -rq` 확인). 새 파일이 없어서 `RTL_SOURCES`, sim 목록도 그대로다.

### 5.2 스크립트, SDC
- `3_SYN`: V5 스크립트와 SDC를 복사, SDC 17번 줄 주기만 10 ns(`6a04cb5`). V5 최상위 SDC는 sweep 마지막 값 4.22 ns였기 때문이다.
- `5_PNR`: V5 tcl 0~5, `clean.tcl`, `tempus.tcl`, mmmc 복사, 변경 없음(`ac1cb2f`). 합성 SDC의 `set_ideal_network` 2줄은 사용자가 PnR용으로 주석 처리(원칙대로).
- `2_SIM`: V5 run/clean 스크립트 복사, 변경 없음(`b40a1bc`).

## 6. 테스트벤치 변경 (`2_SIM/4_TESTBENCH/tb_mcu_top.v`, 커밋 `e0aca45`)
- RTL sim 종료 조건: `uut1.r_pc`(IF PC) → `uut1.r_pc_ex`(EX PC) `== 32'hAC`. 끝 루프(`j 0xAC`)에서 IF PC는 0xAC와 0xB0을 오가므로 EX PC로 판정한다.
- 최종 pc 검사: flush된 NOP을 건너뛰고(`r_ir == 32'h0800002B`까지 대기) `r_pc_ex == 0xAC` 확인.
- 넷리스트 sim(GATE_SIM) 부분은 변경 없음 (8번째 SCLK 후 50클럭에서 종료).

## 7. V6 결과 (10 ns)

### 7.1 합성 (`3_SYN`, 커밋 `8cbc480`)
| 항목 | V5 (`10ns_cg_manual`) | **V6** | 변화 |
|---|---|---|---|
| Slack | 0.5 ps | 4 ps | 둘 다 목표 주기에 맞춘 결과라 비교 의미 없음 |
| 최악 경로 | `r_pc_reg_5` → `r_regs_reg_13_7` | `r_ir_reg_19` → `r_regs_reg_4_1/D` | 시작점이 IR로 |
| Leaf / Sequential | 5,286 / 1,877 | 6,898 / 2,172 | Sequential = FF 2,140 + ICG 32 |
| FF | 1,845 | 2,140 | **+295** |
| GLO-12 (상수 FF 제거) | 258 | 3 | 레지스터 파일 최적화 소실 |
| **셀 면적 (µm²)** | 19,026.144 | **23,682.474** | **+4,656.330 (+24.5%)** |
| `sccpu` | 4,251.060 | 9,011.016 | +4,759.956 |
| `scdatamem` / `uart_ex_top` | 7,428.924 / 5,145.048 | 같음 | 0 |
| Genus 전력 Total | 3.994e-4 | 5.151e-4 | +29.0% |
| 합성 시간 | 3분 0초 | 205 s | |

**FF +295의 내역:**
- 레지스터 파일 +258: V5는 프로그램이 쓰는 $8~$14만 남기고 나머지를 상수로 지웠다(222 FF). V6는 $1~$15 전부(480 FF)가 남는다. 레지스터 번호가 ROM 상수가 아니라 IR FF에서 오기 때문에, Genus가 "쓰이지 않는 레지스터"를 증명할 수 없다(구조적 소실, 원인 추정).
- IR +29: 32비트 중 비트 20, 25, 30은 프로그램 전체에서 0이라 상수로 제거(GLO-12 3개).
- EX PC +8: `r_pc_ex[9:2]`만 남음 (ROM 256 word).
- 비동기 리셋 FF: V5 517 → V6 812 (+295). Tempus Recovery/Removal 검사 수(812 / 517)와 일치 (7.5).
- 셀 종류(`13_gate`): `DFFHQX1` 960 + `DFFQXL` 64(RAM 1,024), `DFFRHQX1` 725, `DFFRHQX4` 16, `DFFRX1` 38, `DFFRX2` 16, `DFFNSRX1` 17, `EDFFHQX1` 304, `TLATNCAX2` 32.
- 값은 `report/09_area`, `13_gate`, `18_pwr`, `19_qor`, `20_timing`, `log/all.log`에서 확인했다.

### 7.2 검증
| 단계 | 결과 |
|---|---|
| RTL function sim (iverilog, 이 환경) | PASS |
| **RTL function sim (xrun)** | **PASS, 867 clk, APB 141, 8,895 ns** (`2_SIM/1_FUNCTION/func_sim.log`) |
| 합성 EC | **미실행** (서버 사정으로 보류) |
| 게이트 sim (`2_PRE`, 합성 SDF) | **PASS, 8,855 ns** (`2_PRE/pre_sim.log`) |
| PnR EC | **미실행** |
| STA (Tempus) | setup 0.870 / hold 0.007 / gating 1.408 ns, 위반 없음 (7.5) |
| post-layout sim MAX / MIN | **둘 다 PASS, 8,855 ns** (7.6) |

- RTL: V5 856 clk / APB 166 / 8,785 ns 대비 +11 clk. 성립한 분기/점프마다 1클럭씩 손해지만, 프로그램의 UART/SPI 대기 루프는 주변장치 시간으로 끝나므로 대기 루프 반복 횟수가 줄어 손해 대부분이 흡수된다. APB 접근(대기 루프의 상태 읽기)이 166 → 141로 준 것이 그 흔적이다(해석은 추정).
- 게이트 sim: UART 첫 하강 675.83 ns(+0.83), SPI 첫/8번째 SCLK 7,225.36 / 8,345.36 ns(+0.36), APB 30.62 ns, word0 ICG 0.21 ns. 지연은 V5와 같고 시각만 100~120 ns 늦다(클럭 수 증가). SDF annotation path delay 93.55%, timing check 44.39%, 경고 812, 에러 0.
- 넷리스트의 `r_ir` Z 비트(20, 25, 30)는 상수로 제거된 비트다. `o_pc`는 [9:2]만 구동된다.

### 7.3 PnR (`5_PNR`, 스크립트 V5와 동일, 커밋 `ebb337a`)
값은 `innovus.log`, `reports/clock/*.rpt`에서 확인했다 (CoreSiteDouble 개수, GDS 요약은 캡처).

| 항목 | V5 | **V6** |
|---|---|---|
| Die (µm) | 238.4 × 237.88 | 259.0 × 258.4 |
| Core 면적 (µm²) | 31,727 (178.4 × 177.84) | **39,473 (199.0 × 198.36, +24.4%)** |
| prePlace WNS / reg2cgate (ns) | 3.547 / 4.198 | 3.652 / 4.323 |
| 경로 수 (reg2reg / cgate / default) | 2,706 (2,145 / 32 / 531) | 3,296 (2,440 / 32 / 826) |
| checkPlace | 5,281, 59.95% | 6,863, 59.86% (23,630 / 39,473) |
| Congestion H / V, overflow | 2.3% / 4.3%, 0 | 2.9% / 4.9%, 0 |
| preCTS WNS / cgate (timeDesign) | 0.514 / 1.469, max_tran 1 | 0.428 / 1.362, max_tran 4넷 −0.312 (CTS 후 해소) |
| CTS 직후 WNS | 0.489 | 1.073 (ccopt 내부 최적화 0.457 → 1.073) |
| postCTS setup / cgate | 0.479 / 1.147 | 0.797 / 1.281, density 63.115% |
| postCTS hold (all / reg2reg / cgate) | 0.002 / 0.054 / 0.360 | 0.001 / 0.051 / 0.302 (hold opt 전 default 713 위반 −0.217, V5 523 / −0.181) |
| postRoute setup / cgate | 0.625 / 1.231 | **0.870 / 1.408**, density 63.116% |
| postRoute hold | 0.002 / 0.054 / 0.361 | 0.007 / 0.051 / 0.287 |
| Filler / GDS instances | 5,974 / 11,897 | 7,699 / 15,489 |
| CoreSiteDouble (BUFX2) 배치 / 최종 | 95 / 132 | 139 / 189 |
| TechSite 위반 | 95 | **0** (아래) |
| DRC / connectivity | 0 | 0 |
| 산출물 GDS / 넷리스트 / SDF | 7.4 MB / 594 KB / 3.4 MB | 9.9 MB / 794 KB / 4.6 MB |

- **CTS**: Clock Gates 32, 버퍼 90(V5 67), 인버터 1. Sink 2,140(상승 2,123, 하강 17). Max leaf fanout 32, avg 20.58, max non-leaf 44, 최대 길이 340.08 µm(V5 243.985). Skew setup 0.101(V5 0.085), hold 0.040(V5 0.032) ns. Setup insertion 0.470~0.571, 평균 0.537 ns(V5 0.513). 클럭 셀 면적 518.472 = 버퍼 205.542 + 인버터 1.026 + ICG 311.904.
- **ICG upsizing**: 최종 넷리스트 `TLATNCAX12` 30 + `TLATNCAX16` 2 (V5 X12 29 + X8 3).
- 버퍼 증가(+23)는 ICG 밖 FF가 821 → 1,116개로 늘었기 때문이다. RAM FF 1,024개는 V5와 같이 ICG가 직접 구동한다.

**발견: TechSite 위반은 floorplan에 CoreSiteDouble 행이 있는지로 갈린다.**
- V6는 `checkDesign -place`에서 IMPSP-365와 TechSite 위반이 0이다. `floorPlan` 명령과 로그는 V5와 같은데, InitDesign DEF에 `CoreSiteDouble` 행 57개가 있다 (`dbGet top.fPlan.rows.site.name -u` → CoreSite CoreSiteDouble).
- 버전별 InitDesign DEF의 행과 PnR 입력 합성 넷리스트의 BUFX2 수:

  | 버전 | 합성 넷리스트 BUFX2 | floorplan 행 | TechSite 위반 |
  |---|---|---|---|
  | V2 | 3 | CoreSite 111 + CoreSiteDouble 55 | 없음 |
  | V3 | 4 | CoreSite 112 + CoreSiteDouble 55 | 없음 |
  | V4 | 0 | CoreSite 112만 | 89 |
  | V5 (10 ns, `698fe15`) | 0 | CoreSite 104만 | 95 |
  | V6 | 9 | CoreSite 116 + CoreSiteDouble 57 | 없음 |

- Innovus가 floorplan 때 넷리스트에 있는 셀의 site 행만 만드는 것으로 보인다(추정, 툴 문서 미확인). 따라서 V4, V5의 TechSite 위반은 설계 문제가 아니라 CoreSiteDouble 행이 없어서 생긴 것이다. V4/V5 README 기록은 바꾸지 않았다.

### 7.4 정적 전력 (Innovus, V5와 같은 조건)
| | V5 | V6 | 변화 |
|---|---|---|---|
| Internal | 0.3211 (73.72%) | 0.4498 (71.43%) | |
| Switching | 0.1140 (26.17%) | 0.1793 (28.48%) | |
| Leakage | 0.00045 | 0.00058 | |
| **Total (mW)** | 0.4355 | **0.6297** | **+44.6%** |
- 셀 면적(+24.5%)보다 많이 늘었다. FF +295와 클럭 버퍼 +23이 매 클럭 토글하는 클럭 핀/FF 내부 전력으로 잡히기 때문으로 본다(추정). 벡터 없이 활동도를 가정한 결과라 참고값이다.

### 7.5 STA (Tempus, `tempus.tcl` V5와 동일, 커밋 `b8cb8d3`)
`tempus.log`에서 확인했다.
- Worst setup **0.870 ns**: `r_ir_reg_18` → `r_regs_reg_3_14/D`. 구간: IR clk→Q와 레지스터 읽기/피연산자 1.933, 가산기 4.292(V5 4.093), 주소 디코드 1.071(V5 0.920), uut4 0.261(V5 0.285), 쓰기 mux 1.046(V5 0.944) ns. **ROM 구간이 빠졌다.**
- Clock gating setup 최악 **1.408 ns** (`g_word[0].u_icg/E`, `TLATNCAX12`, 같은 `r_ir_reg_18` 시작).
- Worst hold **0.007 ns**: `SLVCSN` → `uut7/uut2/r_cs_s_reg_0` (FE_PHC 버퍼 6개, V5 7개).
- RAM FF hold `r_regs_reg_2_0` → `r_ram_reg_0_0/D`: **0.205 ns** (ICG `TLATNCAX12` 0.093 → ECK 0.183 ns, V5 0.153).
- Coverage: Setup/Hold 각 2,444 (V5 2,149, +295), Clock Gating 각 32, Recovery/Removal 829 (812 tested, V5 534/517), PulseWidth 5,173 (4,344 tested), DataCheck 17 untested. 위반 0.
- Parasitics: real net 7,927개 100%, floating 670, no-load 26.
- SDF: `grep -c TLATNCAX` 32, `TLATNCAX2` 0. clk → ICG CK interconnect 0.018~0.034 ns (V5 0.021~0.024).
- 로그 에러 4개: 3개(IMPSP-5234, IMPTCM-10, IMPFP-10172)는 Tempus가 Innovus 설정을 읽을 때 나는 것으로 V5에도 있다. 1개(IMPTCM-48)는 명령 오타이고 바로 다음 명령이 정상 실행됐다.

### 7.6 post-layout sim (`2_SIM/3_POST`, run 스크립트 V5와 동일, 커밋 `45a3f9f`)
`post_sim_max.log`, `post_sim_min.log`에서 PASS와 annotation을 확인했다. 시각은 캡처 값이다. 넷리스트와 SDF는 `5_PNR`의 것과 같다(`cmp` 확인).

| 항목 | presim | MAX (SS) | MIN (FF) | V5 MAX / MIN |
|---|---|---|---|---|
| 결과 | PASS, 8,855 ns | PASS, 8,855 ns | PASS, 8,855 ns | PASS, 8,735 ns |
| UART 첫 하강 (clk 대비) | +0.83 | +0.973 | +0.232 | +1.033 / +0.252 |
| UART 프레임 (ns) | | 5,760 | 5,760.01 | 5,759.99 |
| SPI 첫 SCLK 상승 (clk 대비) | +0.36 | +0.811 | +0.22 | +0.661 / +0.181 |
| APB (ns) | 30.62 | 30.76 | 30.21 | 30.68 / 30.17 |
| word0 게이트 클럭 (clk 대비) | +0.21 | +0.32 | +0.09 | +0.30 / +0.09 |
| word3 게이트 클럭 (clk 대비) | | +0.32 | +0.10 | +0.31 / +0.10 |
- SDF annotation (MAX, MIN 같음): path delay 20,529 / 21,821 (94.08%, V5 91.68%), timing check 10,142 / 13,012 (77.94%, V5 79.09%). $setuphold 4,969 / 5,640 (88.10%), $width 5,173 / 5,536 (93.44%), $hold / $recovery 각 918개 0% (V5도 0%). Timing violation 0.
- 리셋 직후 IR 로드, APB stall 중 IR 유지, 분기 flush(버려진 sw가 RAM에 쓰지 않음), ICG 게이트 클럭이 두 코너 모두 RTL과 같은 클럭에 동작한다.
- word0 enable(`w_we_word`)은 게이트 클럭 상승 뒤(MAX 약 456.4, MIN 약 455.3 ns), clk high 구간에 꺼진다. ICG 래치가 닫혀 있어 글리치 없음.
- PnR 넷리스트에서 `mcu_top`의 디버그 출력(`pc`, `inst`, `aluout`, `memout`)은 구동 셀이 없어 Z다. 파형에는 `uut1.i_inst`를 쓴다.

### 7.7 합성 sweep (기본 설정, 커밋 `a1e8363`)
`3_SYN/<주기>ns` 폴더 8개. 모두 Normal exit, 에러 0. SDC는 17번 줄 `create_clock -period`만 다르고 스크립트는 10 ns와 같다(`diff` 확인). 값은 각 폴더의 `report/`와 `log/all.log`에서 읽었다.

| 주기 (ns) | Slack (ps) | TNS (ps) / 위반 경로 | Sequential | 셀 면적 (µm²) | `sccpu` / `scdatamem` | 런타임 (s) |
|---|---|---|---|---|---|---|
| 10 | 4.2 | 0 / 0 | 2,172 | 23,682.474 | 9,011.016 / 7,428.924 | 205 |
| 4.0 | 0.2 | 0 / 0 | 2,172 | 30,701.682 | 14,502.510 / 8,585.910 | 273 |
| 3.75 | 0 | 0 / 0 | 2,172 | 33,701.706 | 16,676.946 / 9,216.900 | 418 |
| 3.6666665 (`3p67ns`) | 0 | 0 / 0 | 2,172 | 34,291.656 | 17,427.978 / 9,080.442 | 490 |
| 3.6 | 0 | 0 / 0 | 2,172 | 38,187.720 | 20,602.422 / 9,664.236 | 741 |
| **3.57** | **0** | 0 / 0 | 2,172 | 38,086.146 | 20,722.806 / 9,414.576 | 778 |
| 3.55 | −44 | −14,707.7 / 458 | 2,172 | 39,353.256 | 21,023.424 / 10,421.082 | 829 |
| 3.5 | −123 | −46,650.9 / 488 | 2,172 | 65,731.716 | 47,691.216 / 10,113.282 | 1,173 |
- **통과 최소 주기 3.57 ns** (0.05 ns 격자로 3.6 ns). V5 4.22 ns(격자 4.25 ns).
- `3p67ns` 폴더의 SDC 값은 3.6666665다. 기록은 SDC 값 그대로 한다.
- 최악 경로는 모든 주기에서 `r_ir_reg_*` → `uut1/r_regs_reg_*/D`(EX 단계). 최악 100 경로의 끝점: 3.57 ns는 `r_regs` 87 + `r_pc` 13(분기 목표 경로도 경계에 들어옴), 3.55, 3.5 ns는 100개 모두 `r_regs`. ICG enable(`u_icg/E`) 경로는 어느 주기에서도 최악 100 경로 밖이다.
- GLO-12 3(IR 상수 비트), GLO-45 2가 모든 주기에서 같다. V4/V5처럼 주기에 따라 상수 FF 최적화가 바뀌지 않으므로 Sequential이 2,172로 일정하다.
- 3.6 ns에서 면적이 3.67 ns 대비 크게 늘고(+11.4%), 3.5 ns에서는 실패하면서 65,732로 튄다. 경계에서 툴이 큰 셀과 복제로 버티는 구간이다.

**판정 (V5 → V6, 각자 통과 최소 주기)**
| | V5 | V6 | 변화 |
|---|---|---|---|
| 통과 최소 주기 | 4.22 ns | 3.57 ns | **−15.4%** |
| 클럭 수 (function sim) | 856 | 867 | +1.3% |
| **실행 시간** (클럭 수 × 주기) | 3,612 ns | **3,095 ns** | **−14.3%** |
| 0.05 ns 격자 기준 | 4.25 × 856 = 3,638 ns | 3.6 × 867 = 3,121 ns | −14.2% |
| 최소 주기에서 셀 면적 | 38,177.802 | 38,086.146 | −0.2% |
| 최소 주기에서 Sequential | 2,135 | 2,172 | +37 = IR 29 + EX PC 8 |
- 가설(IF/EX 분리로 주기가 줄고, 분기 손해를 넘어 실행 시간이 짧아진다)은 **합성 기준으로 지지**된다. 클럭 수 +1.3%보다 주기 감소가 훨씬 크다.
- 10 ns의 면적 +24.5%는 파이프라인 비용이 아니다. V5는 4.3 ns 이하에서 상수 FF 최적화가 빠지므로(V5 README 7.8), 경계 근처에서는 두 버전 모두 "최적화 없음" 상태가 되고 FF 차이가 정확히 파이프라인 레지스터 37개만 남는다. 그래서 최소 주기 비교는 통제 sweep 없이도 같은 조건이다.
- 한계: 합성 기준이다. 최소 주기에서의 PnR은 하지 않았다.

## 8. 단계별 상태
| 단계 | 내용 | 상태 |
|---|---|---|
| 0 | 폴더 생성 (`1_RTL` → `3_SYN` → `2_SIM` → `5_PNR`) | 완료. `4_EC` 없음 |
| 1 | RTL 변경, function sim | **완료** (PASS, 867 clk) |
| 2 | 합성 10 ns | **완료** (7.1) |
| 3 | 게이트 sim | **완료** (PASS) |
| 4 | EC (합성, PnR) | **보류** (서버 사정) |
| 5 | PnR, 정적 전력, STA, post sim MAX/MIN | **완료** (7.3~7.6) |
| 6 | 합성 sweep (기본 설정) | **완료** (7.7, 최소 주기 3.57 ns) |
| 7 | 통제 sweep (상수 FF 최적화 OFF, V2~V6) | 미착수, 선택 (V4 결론 확정용. V6 결론에는 필요 없음, 7.7) |
| 8 | 비교표 V6 열, 정리 문서, 태그 `v6` | 미착수 |

### 포트폴리오 문서 (사용자 로컬 docx, 저장소에 없음)
| 문서 | 상태 |
|---|---|
| `2_FUNCTION_SIM_V6.docx` | 캡션 완료 |
| `3_SYN_V6.docx` | 캡션 완료 |
| `5_PRESIM_V6.docx` | 캡션 완료 (그림 9장, function sim 그림과 같은 구간) |
| `6_PNR_V6.docx` | 캡션 완료 (2-8 CoreSiteDouble 행 확인 추가) |
| `8_STA_V6.docx` | 캡션 완료 (T-1 ~ T-8) |
| `9_1_POST_SIM_MAX_V6.docx` / `9_2_POST_SIM_MIN_V6.docx` | 캡션 완료 (각 10장) |

### 남은 단계에서 볼 점
- **sweep (완료)**: 최소 주기 3.57 ns로 V5보다 15.4% 짧고, 실행 시간은 14.3% 짧다(7.7). 경계 근처에서는 V5도 상수 FF 최적화가 빠지므로 면적도 같은 조건으로 비교된다.
- **최소 주기 PnR (선택)**: 합성 결과만 있다. 필요하면 3.6 ns 근처에서 PnR로 확인한다(사용자 결정).
- **EC**: RTL과 넷리스트 양쪽에 IR이 있어 매칭 자체는 문제없을 것으로 예상(추정). 비교 point에 IR 29, EX PC 8이 추가된다.

## 9. 진행 기록
날짜는 커밋 날짜 기준이다.
- 2026-12-07: V6 주제를 2단 파이프라인으로 결정(사용자). `1_RTL` 복사(`69085ac`), RTL 변경(`0678d06`, NOP flush), iverilog function sim PASS. `3_SYN` 생성, 주기 10 ns(`6a04cb5`).
- 2026-12-08: `2_SIM` 생성(`b40a1bc`), 테스트벤치 EX PC 기준으로(`e0aca45`). `5_PNR` 생성(`ac1cb2f`).
- 2026-12-09: 합성(사용자, `8cbc480`): FF +295, 셀 면적 +24.5%. 원인 분석 후 재합성하지 않고 기록하기로 결정. xrun function sim PASS(`dad813d`, 867 clk), 게이트 sim PASS(`03e8002`, 8,855 ns), PnR(`ebb337a`). V6에서 TechSite 위반 0 발견, CoreSiteDouble 행 유무로 원인 확인(7.3).
- 2026-12-10: Tempus(`b8cb8d3`): setup 0.870 / hold 0.007 / gating 1.408 ns, coverage +295가 비동기 리셋 FF 증가와 일치. post sim MAX/MIN PASS(`45a3f9f`), 로그와 캡처 값 대조. 각 문서 캡션 완료. README 작성.
- 2026-12-10: 합성 sweep(사용자, `a1e8363`) 8개 주기. 통과 최소 주기 3.57 ns(V5 4.22), 실행 시간 −14.3%, 최소 주기에서 면적 같음, Sequential +37. 가설 지지(7.7).

# V5 작업 지침: 데이터 RAM clock gating (새 세션은 이 파일부터 끝까지 읽을 것)

이 파일은 V5의 **인수인계 문서이자 진행 기록**이다. 이전 대화가 없어도 여기만 읽으면 이어갈 수 있게 썼다. 사용자와는 **반말**로 대화한다.
- 기준 계획서: `V2/docs/MCU_계획서_V번호수정본.docx` (5장 V5 항목, 6장 비교표, 9장 체크리스트). V5 실행 계획 상세(`V5 실행 계획: 전력/면적 축 실험`)는 사용자가 채팅에 첨부한 문서이며, 핵심 내용은 이 파일 3장과 8~10장에 옮겨 두었다.
- 바로 이전 버전(비교 기준) 상세: `V4/README.md`.
- 루트 `CLAUDE.md`의 진행 방식(가이드 우선, 시킨 것만 한다)을 그대로 따른다.

---

## 1. 프로젝트 한 줄 요약
자작 MIPS MCU(단일 사이클 CPU, 명령어 ROM 256 word, 데이터 RAM 32 word(FF 배열), APB 브리지, UART(FIFO), SPI master/slave)를 GPDK045로 RTL부터 GDS까지 구현하고, **버전마다 한 가지만 바꿔** PPA 변화를 측정/해석하는 포트폴리오다.
- 도구: Genus 22.17, Conformal, Innovus, Tempus, Xcelium 22.03(xrun). **사용자가 학교 서버에서 직접 실행**한다. 이 클라우드 환경에는 EDA 툴이 없다 (iverilog만 가능).

## 2. 버전과 폴더
| 폴더 | 내용 | git 태그 |
|---|---|---|
| `V1` | 패드 포함 완성본 | `v1-pad` |
| `V2` | 패드 없는 코어 단독 기준선 | `v2-core` |
| `V3` | 가산기 구조 교체(Kogge-Stone) | `v3` |
| `V4` | 주소 디코드 레지스터화 (V3 기반) | `v4` (사용자 로컬, 아직 미푸시) |
| **`V5`** | **데이터 RAM clock gating, 수동 ICG (V4 기반)** | `v5` (예정) |
| `V6` | SPI FIFO | 후순위 |

## 3. V5 범위, 결정 사항, 가설
- **D1 (확정): V4 위에서 시작 (누적).** V4에서 병목이 RAM 접근 조합 경로(`w_in_apb`)로 옮겨갔고, V5가 같은 RAM을 건드리므로 서사가 이어진다. **비교 기준은 V4를 V5 플로우로 다시 측정한 값**(`3_SYN/10ns_base`)이다.
- **D2 (확정): A안, RAM clock gating.** 처음에는 Genus 자동 gating(`lp_insert_clock_gating`)으로 시작했으나, 자동 옵션이 CPU 레지스터 파일의 상수 FF 최적화를 꺼 버리는 부작용이 확인되어(6장) **수동 ICG(RTL에 `TLATNCAX2` 32개 인스턴스)로 전환**했다 (사용자 승인, 2026-12-04). B안(RAM 구조 변경)과 C안(옵션 sweep)은 하지 않는다.
- **적용 범위:** `scdatamem`(데이터 RAM)만. CPU/UART/SPI/FIFO는 V4와 동일.

### 가설과 판정 기준 (결과 보기 전에 고정)
| 가설 | 지지 조건 | 기각/부분 지지 조건 | 현재 상태 |
|---|---|---|---|
| H1. 전력이 줄어든다 | 활동 기반 전력에서 V4 대비 유의미한 감소. 감소분이 clock network, sequential에서 나옴 | 감소 없음/증가 | **정적 분석에서 지지** (Innovus 정적, 활동 0.2, 8 ns: 0.712 → 0.4355 mW, −38.8%, 7.4). 활동 기반은 미측정 |
| H2. RAM 면적이 줄어든다 (enable mux 제거) | 합성 면적 감소 | ICG 오버헤드로 면적 증가 | **합성 단계 지지** (`scdatamem` −29.2%, 전체 −13.9%, 7장) |
| H3. 타이밍은 크게 변하지 않는다 | 합성 최소 주기(V4 4.25 ns), WNS가 V4와 비슷 | gating check 경로가 새 critical path가 되면 부분 지지 | **10 ns에서 지지** (Tempus setup WNS 0.625 ns, gating check slack 1.231 ns로 최악 경로 아님, 7.5). 합성 sweep에서도 지지: 통과 최소 4.22 ns(0.05 ns 격자로는 V4와 같은 4.25 ns), 4.25 ns 이하 최악 경로는 V4와 같은 PC → 레지스터 파일 경로, gating check는 4.3 ns에서만 Path 2(slack 0)까지 올라오고 4.25 ns 이하에서는 최악 100 경로 밖 (7.8) |
| H4. 클럭 트리가 달라진다 | sink/skew/latency 변화를 수치로 설명 가능 | 변화 없음도 결과로 기록 | **지지** (clock gate 32, 버퍼 129 → 67, setup skew 0.051 → 0.085 ns, ICG는 CTS가 X2 → X12/X8로 upsize, 7.3) |
- "유의미"의 기준은 재현 오차를 먼저 보고 정한다. 합성은 같은 설정 재실행 시 면적/FF/전력/slack이 소수점까지 같았다 (6.4).
- 정적 분석(입력 활동 0.2)에서는 gating 효과가 안 보일 수 있다. 그 자체가 해석 거리다.

## 4. V4 RAM 구조 (바꾸기 전)
- RTL `1_RTL/scdatamem.v`: 비동기 읽기, `always @(posedge clk) if (i_we) r_ram[i_addr[6:2]] <= i_wdata;`.
- 쓰기 enable: `mcu_top.v`에서 `.i_we(w_wmem & ~w_in_apb)`. **V4 병목 `w_in_apb`가 V5에서 ICG enable 핀으로 이어진다** (H3 위험 지점).
- V4 합성(`V4/TOP/3_SYN`) `scdatamem`: `EDFFHQX1`(enable mux 내장 FF) 1,024개 + 읽기 mux + enable 디코드, 셀 면적 10,494.954 µm². 칩 전체 `EDFFHQX1` 1,328개 / 11,354.400 µm² (개당 약 8.55 µm²).

## 5. 최종 변경 내용 (V4 대비)

### 5.1 RTL: `1_RTL/scdatamem.v` (이 파일 하나)
```verilog
genvar  w;
generate
for (w = 0; w < 32; w = w + 1) begin : g_word
    wire            w_we_word   =   i_we & (i_addr[6:2] == w)  ;   // write this word
    wire            w_gclk                                      ;   // gated clock

    TLATNCAX2 u_icg (.E(w_we_word), .CK(clk), .ECK(w_gclk));

    always @(posedge w_gclk) begin
        r_ram[w]    <=  i_wdata ;
    end
end
endgenerate
```
- word마다 ICG 1개. word 클럭은 그 word에 쓰는 사이클에만 돈다. FF에 enable이 없으므로 `EDFFHQX1` 대신 일반 DFF로 합성된다.
- 배열 이름 `r_ram`은 V4와 같게 유지했다. 테스트벤치 `tb_mcu_top.v` 222~225줄이 `u_mcu_top.uut3.r_ram[0..3]`을 계층 경로로 검사하기 때문이다 (처음에 word별 `r_word`로 나눴다가 컴파일 실패로 되돌림). 덕분에 **테스트벤치 수정 없음**, 합성 FF 이름도 V4와 같은 `r_ram_reg_*`.
- 비동기 읽기, 포트, `initial` 초기화, `mcu_top.v` 연결은 V4와 동일. 새 파일이 없어서 `RTL_SOURCES`, sim 목록, EC Golden 목록도 그대로다.
- ICG 셀 확인 (사용자 실행, `slow_vdd1v0_basicCells.lib`):
  | 타입 (`clock_gating_integrated_cell`) | 셀 | 사이즈 | 핀 |
  |---|---|---|---|
  | `latch_posedge` | `TLATNCAX*` | X2, 3, 4, 6, 8, 12, 16, 20 | E, CK, ECK (+ 내부 노드 EINT) |
  | `latch_posedge_precontrol` | `TLATNTSCAX*` | 같음 | E, SE, CK, ECK |
  - 설계에 scan이 없어서 SE가 없는 **`TLATNCA*`** 를 쓴다 (사용자 결정).
  - 시뮬레이션 모델(`slow_vdd1v0_basicCells.v`): `not` → `altos_latch` → `and`, `specify (CK => ECK) = 0`. RTL sim에서 지연 0이라 race 없음.
  - 초기 X: ECK가 `0→X`여도 `posedge`로 잡히지만, 테스트벤치가 시간 0부터 리셋(`clrn = 0`)을 걸고 CPU 레지스터 파일이 리셋 때 0으로 초기화되어 E가 X가 되지 않는다.

### 5.2 합성 스크립트
- 새 파일 `3_SYN/script/v5_clock_gating.tcl`: `set_dont_use [get_lib_cells */TLATNCA*] false` 한 줄. `dont_use_45nm.tcl`의 `*/TLA*`가 ICG 셀까지 막기 때문이다 (`dont_use_45nm.tcl`은 수정하지 않음).
- `3_SYN/script/syn_mcu_core_top.tcl` (V4 대비 diff):
  ```diff
   107: source -verbose  ./cons/dont_use_45nm.tcl ; ...
  +
  +# [V5] Allow the manually instantiated ICG cells (TLATNCAX2 in 1_RTL/scdatamem.v)
  +source -verbose  ./script/v5_clock_gating.tcl ; # [V5]
   ...
   202: report_timing -nworst 100 -net ...
  +report_clock_gating                       > ${RPT_DIR}/21_${TOP_DESIGN}_SYN_cg.rpt ;# [V5]
  +report_clock_gating -gated_ff            >> ${RPT_DIR}/21_${TOP_DESIGN}_SYN_cg.rpt ;# [V5]
  +report_clock_gating -ungated_ff          >> ${RPT_DIR}/21_${TOP_DESIGN}_SYN_cg.rpt ;# [V5]
  ```
  - `report_clock_gating`은 이 Genus 버전에서 obsolete 경고(TUI-42)가 나오지만 동작한다. 대체 명령은 `report_clock_gates`.
- 수정하지 않은 것: SDC, `dont_use_45nm.tcl`, pad용 스크립트, `tempus_syn.tcl`, 테스트벤치, sim 스크립트.

## 6. 자동 gating 시도와 수동 전환 (시행착오 기록)
모든 실행은 10 ns, 같은 SDC. 결과 폴더는 `3_SYN/<이름>/`(log, report, mapped, script)이며 git에도 남아 있다.

### 6.1 실행 목록
| 실행 | 폴더 / 커밋 | 설정 | 결과 요약 |
|---|---|---|---|
| 1 | (폴더 삭제) `63ffa3b` | 자동, 옵션을 elaborate 뒤에 설정 | `lp_insert_clock_gating` 무시(POPT-104), `lp_clock_gating_min_flops`가 root 속성이 아니라 에러(TUI-182)로 중단 |
| 2 | (폴더 삭제) `5c41401` | 자동, module 단위 exclude | **gating 0개.** `scdatamem`만 빼고 module을 제외했는데 부모 `mcu_top`의 exclude가 하위로 상속되어 RAM까지 제외 (2,103개 전부 제외) |
| 3 | `10ns_cg_instexcl` (`c08030e`) | 자동, FF inst 단위 exclude (RAM 1,024개만 대상) | gating 32개, gated FF 1,024. 단 GLO-12 2회, FF +258 |
| A | `10ns_base` (`00387f4`) | 자동 옵션 OFF (V4 RTL, V5 플로우) | **V4와 완전히 일치** (6.3) |
| B | `10ns_cg_noexcl` (`00387f4`) | 자동, exclude 없음 (진단용) | gating 118개, GLO-12 여전히 2 → exclude는 원인이 아님 |
| 재실행 | (폴더 삭제) `9a589c5` | 3과 같은 설정 | 3과 소수점까지 같은 결과 (재현 오차 0). 대조군 설정 실수로 생긴 실행 |
| 대조군 | `10ns_cg_allexcl` (`1fe31ce`) | 자동 옵션 ON, FF 전부 exclude (gating 0) | GLO-12 2, 면적 25,910.604 → 옵션 자체가 부작용의 원인 |
| **최종** | `10ns_cg_manual` (`698fe15`) | **수동 ICG (RTL), 자동 옵션 OFF** | gating 32, GLO-12 258, 면적 19,026.144 (7장) |

### 6.2 핵심 발견: 자동 gating 옵션이 상수 FF 최적화를 끈다
- V4/A에서는 Genus가 CPU 레지스터 파일 중 프로그램이 쓰지 않는 레지스터의 FF 258개를 상수로 대체해 지운다 (GLO-45 → GLO-12 258회).
- `lp_insert_clock_gating true`(elaborate 전 설정)를 켜면 gating을 하나도 넣지 않아도(대조군) 이 최적화가 2회로 줄고, FF가 1,845 → 2,103(+258), `sccpu` 면적이 4,254 → 7,951 µm²로 는다.
- 원인 메커니즘(추정, 미확인): gating 옵션이 elaborate 단계에서 FF의 enable을 clock gating 후보로 분리해 모델링하면서, "enable이 항상 0인 피드백 FF" 패턴을 상수 최적화가 알아보지 못한다.
- 결과적으로 자동 방식은 V4 대비 변경이 둘(RAM gating + 상수 FF 최적화 상실)이 되어 "버전당 변경 하나" 원칙에 어긋난다.

### 6.3 대조군으로 분리한 효과 (자동 방식, 10 ns 합성)
| 지표 | A `10ns_base` | 대조군 `10ns_cg_allexcl` | 자동 `10ns_cg_instexcl` |
|---|---|---|---|
| gating 옵션 / 실제 gating | OFF / 0 | ON / 0 | ON / RAM 1,024 FF |
| GLO-12 | 258 | 2 | 2 |
| FF (+ICG) | 1,845 | 2,103 | 2,103 (+32) |
| 셀 면적 (µm²) | 22,097.646 | 25,910.604 | 22,850.388 |
| `sccpu` | 4,254.480 | 7,950.816 | 7,955.262 |
| `scdatamem` | 10,494.954 | 10,494.954 | 7,434.738 |
| Genus 전력 Total | 6.157e-4 | 7.570e-4 | 5.453e-4 |
- 옵션 부작용(A → 대조군): 면적 **+3,812.958 (+17.3%)**, FF +258, Genus 전력 +22.9%.
- 순수 RAM gating(대조군 → 자동): 면적 **−3,060.216 (−11.8%)**. 감소분이 `scdatamem` 감소분과 정확히 같다.
- 합계(A → 자동): 면적 +752.742 (+3.4%). 부작용이 gating 이득보다 커서 V4보다 커진다 → 수동 ICG로 전환.

### 6.4 그 밖에 배운 것
- `lp_insert_clock_gating`은 **elaborate 전에** 설정해야 한다 (POPT-104).
- `lp_clock_gating_min_flops`, `lp_clock_gating_control_point`는 root가 아니라 design/module 속성이다. `control_point` 기본값이 `precontrol`이라 `TLATNTSCA` 타입을 찾는다.
- `lp_clock_gating_exclude`를 module에 걸면 하위 계층으로 상속된다. 범위를 좁히려면 FF inst 단위로 건다. 경로 `*/u_mcu_top/uut3/*`로 RAM을 골라야 한다 (`rx_fifo`도 인스턴스 이름이 `uut3`, `u_mcu_top/uut5/uut3`).
- `lp_insert_discrete_clock_gating_logic` 기본값 false: 쓸 수 있는 ICG가 없으면 에러 없이 gating을 안 한다.
- 합성은 같은 설정 재실행 시 결과가 소수점까지 같다 (재현 오차 0).

## 7. 최종 V5 결과 (합성, 10 ns, `3_SYN/10ns_cg_manual`)
| 항목 | A `10ns_base` (= V4) | **V5 수동 ICG** | 변화 |
|---|---|---|---|
| GLO-12 (상수 FF 제거) | 258 | 258 | 유지 |
| ICG (`TLATNCAX2`) | 0 | 32 (전부 Non-RC) | |
| Gated / Ungated FF | 0 / 1,845 | 1,024 / 821 | |
| `EDFFHQX1` / `DFFHQX1` | 1,328 / 0 | 304 / 1,024 | RAM FF 1,024개가 enable 없는 DFF로 |
| Leaf / Sequential | 5,252 / 1,845 | 5,286 / 1,877 | Sequential +32 (= ICG) |
| **셀 면적 (µm²)** | 22,097.646 | **19,026.144** | **−3,071.502 (−13.9%)** |
| `scdatamem` | 10,494.954 | 7,428.924 | −3,066.030 (−29.2%) |
| `sccpu` | 4,254.480 | 4,251.060 | −3.420 |
| `uart_ex_top` / `spi_apb_top` / `spi_slave_apb_top` | 5,145.048 / 769.158 / 674.082 | 같음 | 0 |
| Genus 전력 Total | 6.157e-4 | 3.994e-4 | −35.1% |
| ├ register | 4.501e-4 | 2.532e-4 | −43.8% |
| ├ logic | 1.650e-4 | 1.255e-4 | −24.0% |
| └ clock | 5.56e-7 | 2.079e-5 | 증가 (ICG가 clock 항목으로 잡힘) |
| MAIN_CLOCK slack | 2.1 ps | 0.5 ps | 둘 다 목표 주기에 맞춘 최적화 결과라 비교 의미 없음 |
| 로그 경고 종류/개수 | | A와 동일 | 새 경고 없음 |
- 면적 감소(−3,071.5)는 6.3에서 분리한 순수 gating 효과(−3,060.2)와 거의 같다. 수동 방식은 부작용 없이 gating 효과만 남긴다.
- 전력은 Genus 기본 활동률 추정치다. H1 판단에는 쓰지 않고, 계획한 정적/활동 기반 측정으로 다시 본다.
- `21_cg.rpt`의 Toggle Saving 0.00은 수동 ICG라 Genus가 절감률을 추정하지 않았기 때문이다.
- clock gating check 경로는 10 ns에서 최악 100 경로(`20_timing.rpt`) 밖이다.
- 최악 경로(`20_timing.rpt` Path 1): `r_pc_reg_5` → ROM 1,276 → CPU 디코드 1,176 → 가산기 `u_add` 4,630 (41셀) → 주소 비교 872 → 읽기 mux 746 → 레지스터 파일 쓰기 선택 560 ps → `r_regs_reg_13_7`. 데이터 경로 9,790 ps(V4 9,788), slack 0 ps. 끝점과 가산기 뒤 구간은 V4와 같고 시작 FF만 `r_pc_reg_3` → `r_pc_reg_5`. 구간 경계는 V4 문서와 같다(가산기 뒤 CPU 안 OAI2BB1X1 174 ps는 구간에서 제외).
- 합성 시간 3분 0초 (init 8 s, Elaboration 9 s, GENERIC 1:21, MAPPED 50 s, OPT 19 s, FINAL 13 s). V4 문서 값은 3분 31초.
- `00_check_design`: V4와 같고 Assigns만 98 → 97 (원인 미확인).
- 셀별 내부 전력(`13_gate`, nW, 참고용): V4 `EDFFHQX1` 282,374.694 → V5 `DFFHQX1` 27,731.486 + `EDFFHQX1` 58,026.639 + `TLATNCAX2` 6,514.330.
- 모든 숫자는 `3_SYN/10ns_base`, `3_SYN/10ns_cg_manual`의 `09_area`, `13_gate`, `18_pwr`, `19_qor`, `21_cg` 리포트와 `log/all.log`(GLO-12 개수)에서 확인했다.

### 검증
| 단계 | 결과 |
|---|---|
| RTL function sim (iverilog, ICG 대체 모델, 이 환경) | PASS, 856 clk, 8,785 ns (V4와 동일) |
| **RTL function sim (xrun, 서버 셀 모델)** | **PASS, 856 clk, APB 166, 8,785 ns** (`2_SIM/1_FUNCTION/func_sim.log`, 2026-12-04 00:38) |
| 합성 EC (Conformal) | **PASS**, 1,885 points (7.1) |
| 게이트 sim (`2_PRE`, 합성 SDF) | **PASS**, 8,735 ns (7.2) |
| PnR EC (syn_final vs PnR 넷리스트) | **PASS**, 1,885 points (7.3) |
| STA (Tempus) | setup 0.625 / hold 0.002 ns, 위반 없음 (7.5) |
| post-layout sim MAX / MIN | **둘 다 PASS**, 8,735 ns (7.6) |

아래 7.1~7.7의 합성 이후 수치는 EC 로그(`4_EC/log/all.log`, 저장소에 있음)를 빼면 **사용자 캡처(포트폴리오 docx 스크린샷)에서 읽은 값**이다. PnR/Tempus/post sim 리포트와 로그 원본은 저장소에 없다.

### 7.1 합성 EC (`4_EC`, 스크립트 V4와 동일)
- Golden `fv_map.v.gz` vs Revised `syn_final`. **PASS**.
- Compared points: PO 8 / DFF 1,845 / DLAT 32 = **1,885** (V4 1,853). DLAT 32개가 ICG 래치다. Key points 1,877.
- V5에서 새로 나온 항목: "Multiple clocks in the design: yes" (게이트 클럭 32개 때문). Duplicate module definition 경고는 V4와 같다.

### 7.2 게이트 sim (`2_SIM/2_PRE`, 합성 넷리스트 + SDF)
- **PASS**, 8,735 ns 종료. UART 첫 하강 575.83 ns, SPI 첫/마지막 SCLK 상승 7,105.36 / 8,225.36 ns, APB 30.6 ns. 모두 V4와 같다.
- ICG CK→ECK(word0 게이트 클럭) 0.21 ns, r_ram_0 확정 약 355.48 ns. word3 0xA5 쓰기 8,575.21 ns.

### 7.3 PnR (`5_PNR`, 스크립트 0~5, mmmc, `tempus.tcl` 모두 V4와 동일)
| 항목 | V4 | V5 |
|---|---|---|
| Core 면적 (µm²) | 36,848 | 31,727 (178.4 × 177.84, −13.9%) |
| Die (µm) | | 238.4 × 237.88 |
| checkPlace | | 5,281 placed, density 59.95% |
| Congestion H / V, overflow | | 2.3% / 4.3%, 0 |
| 최종 density | | 62.318% |
| Filler | 6,837 | 5,974 |
| CoreSiteDouble (BUFX2 TechSite) | 98 | 132 |
| GDS instances | | 11,897 |
- 단계별 WNS (setup): prePlace 3.547 (reg2cgate 4.198, 32 경로) → preCTS 0.514 (max_tran 위반 1개 −0.004, CTS 뒤 해소) → postCTS 0.479 → postRoute 0.625 ns. reg2cgate: postCTS 0.360, postRoute 1.231 ns.
- Hold (postCTS/postRoute): all 0.002, reg2reg 0.054, reg2cgate 0.360/0.361 ns.
- DRC, connectivity: 모든 단계 0.
- **CTS**: Clock Gates 32, 버퍼 67 (V4 129), 인버터 1. Max leaf fanout 32, 최대 길이 243.985 µm. Skew setup 0.085 (V4 0.051), hold 0.032 ns. 평균 insertion delay 0.513 ns. ICG는 클럭 루트에 바로 붙고(약 0.23 ns), RAM FF 도착은 약 0.53~0.54 ns.
- **ICG upsizing (CTS가 수행)**: 최종 넷리스트 `TLATNCAX12` 29개(9.576 µm²) + `TLATNCAX8` 3개(7.866 µm²) = 301.302 µm². 합성 때 X2 32개(175.104 µm²) 대비 +126.198 µm² (합성 셀 면적의 약 0.66%). 클럭 셀 면적 455.202 = 버퍼 152.532 + 인버터 1.368 + ICG 301.302.
- PnR EC (`4_EC/POST`, syn_final vs `5_PNR/mcu_core_top.v`): **PASS**, 1,885 points.
- IMPSP-365 / TechSite 마커: V4와 같은 LEF(BUFX2 site CoreSiteDouble) 문제. 무해하고, 플로우를 V4와 같게 두기 위해 고치지 않는다.

### 7.4 정적 전력 (Innovus, 입력 활동 0.2, 8 ns)
- Total **0.4355 mW** (V4 0.712, **−38.8%**). Internal 73.72%, switching 26.17%, leakage 0.10%.
- 활동 기반(VCD/SAIF) 전력은 아직 측정하지 않았다.

### 7.5 STA (Tempus, `tempus.tcl` V4와 동일)
- Worst setup **0.625 ns**: `r_pc_reg_2` → `r_regs_reg_13_13`. 구간: ROM 1.198, 디코드 1.367, 가산기 4.093, `w_in_apb`/`w_req` 0.920, uut4 0.285, 쓰기 mux 0.944 ns.
- Clock gating setup 최악 **1.231 ns** (`g_word[13].u_icg/E`, `TLATNCAX12`).
- Worst hold **0.002 ns**: `SLVCSN` → uut7 `r_cs_s_reg_0` (FE_PHC 버퍼 7개). RAM FF hold는 0.153 ns(ICG `TLATNCAX8` 지연 0.091 → ECK 0.194, launch FF는 버퍼 2개 거쳐 0.183 ns).
- Coverage: Setup/Hold 각 2,149 (V4 3,173, 차이 1,024 = RAM FF 수), Library Clock Gating Setup/Hold 각 32, Recovery/Removal 534 (517 tested, 17 untested), DataCheck 17 untested, PulseWidth 4,288 (3,754 tested).
- Parasitics: real net 6,044개 100% annotate, floating 634 + no-load 21.
- SDF: ICG가 X12/X8로 바뀌어 `grep TLATNCAX2`는 0, `grep -c TLATNCAX`는 32. clk → ICG CK interconnect 0.021~0.024 ns.
- `check_timing`, `write_sdf` 화면은 캡처하지 않았다.

### 7.6 post-layout sim (`2_SIM/3_POST`, run 스크립트 V4와 동일)
| 항목 | pre-layout | MAX (SS) | MIN (FF) | V4 MAX |
|---|---|---|---|---|
| 결과 | PASS | PASS, 8,735 ns | PASS, 8,735 ns | PASS |
| UART 첫 하강 (ns) | 575.83 | 576.033 | 575.252 | 575.998 |
| UART 프레임 (ns) | | 5,759.99 | 5,759.99 | 5,759.96 |
| SPI 첫 / 마지막 SCLK 상승 (ns) | 7,105.36 / 8,225.36 | 7,105.661 / 8,225.661 | 7,105.181 / 8,225.181 | 7,105.791 |
| APB (ns) | 30.6 | 30.68 | 30.17 | 30.69 |
| word0 게이트 클럭 (clk 대비) | +0.21 | +0.30 | +0.09 | |
| r_ram_0 0x37 확정 (ns) | 약 355.48 | 약 355.55 | 약 355.12 | |
| word3 게이트 클럭 (clk 대비) | | +0.31 | +0.10 | |
- SDF annotation (MAX, MIN 같음): path delay 14,750/16,088 (91.68%, V4 91.66%), timing check 8,667/10,958 (79.09%, V4 10,587/12,883 82.18%). $setuphold 4,379/5,054 (86.64%, V4 7,042개 90.36%), $width 4,288/4,656 (92.10%), $hold/$recovery 각 624개 0% (V4도 0%).
- word3: `w_we_word`는 clk high 구간(MAX 약 8,577.4, MIN 약 8,575.45 ns)에 내려간다. ICG 래치가 닫힌 구간이라 게이트 클럭에 글리치가 없다.
- V4 MIN 시간값은 V4 MIN 문서가 없어 비교하지 않았다. 저장소의 `3_POST/max|min/*.log`, `3_POST/max/mcu_core_top.v`는 V4 실행 결과가 그대로 남은 파일이다 (V5 실행 결과 아님).

### 7.7 실험 원칙 대비 변경과 특이 사항 (합성 이후)
- `2_SIM/2_PRE/run_pre.tcl`과 테스트벤치 261줄(`$sdf_annotate`): 넷리스트/SDF 경로를 `3_SYN/10ns/mapped` → `3_SYN/mapped`로 바꿨다 (사용자, `0374e37`). V5는 `10ns` sweep 폴더가 없어 V4 넷리스트를 읽을 위험이 있었기 때문이다. `2_PRE/clean.tcl`에 `*.X` 추가.
- `3_SYN/mapped/mcu_core_top_syn_final.sdc` 61~62줄 `set_ideal_network`를 PnR용으로 주석 처리(사용자, 원칙대로). 백업 `10ns_cg_manual`은 원본 유지.
- `5_PNR/0_InitDesign.tcl`에 `file mkdir snap`이 없어 첫 실행 끝에 EMS-19. 사용자가 snap 폴더를 만들어 해결(스크립트는 V4와 같게 둠). 저장소의 `5_PNR`에 `clean.tcl`이 없다.
- CTS가 ICG를 X2 → X12/X8로 키웠다 (7.3). RTL과 합성은 X2다.

### 7.8 합성 sweep (기본 설정, `3_SYN/<주기>/`)
SDC 17번 줄 주기만 바꿨다. SDC 나머지 줄, `syn_mcu_core_top.tcl`, `v5_clock_gating.tcl`은 `10ns_cg_manual`과 같고, 모든 실행이 Normal exit, Error 0이다 (커밋 `7ba4db4`, `1652d1a`). 값은 각 폴더의 `19_qor`, `09_area`, `20_timing`, `log/all.log`에서 확인했다.

| 주기 (ns) | Slack (ps) | TNS / 위반 경로 | GLO-12 / GLO-45 | Sequential | 셀 면적 (µm²) | `sccpu` / `scdatamem` | 런타임 (s) |
|---|---|---|---|---|---|---|---|
| 4.5 | 0 | 0 / 0 | 278 / 22 | 1,857 | 22,586.706 | 6,465.168 / 8,120.448 | 252 |
| 4.3 | 0 | 0 / 0 | 0 / 0 | 2,135 | 33,985.566 | 16,483.716 / 9,025.722 | 467 |
| 4.25 | 0 | 0 / 0 | 0 / 0 | 2,135 | 37,297.152 | 19,116.432 / 9,495.972 | 915 |
| **4.22** | **0** | 0 / 0 | 0 / 0 | 2,135 | 38,177.802 | 19,930.734 / 9,728.874 | 917 |
| 4.21 | **−5.6** | −891.3 / 266 | 0 / 0 | 2,135 | 38,394.972 | 20,086.002 / 9,638.928 | 912 |

- **통과 최소 주기 4.22 ns.** 4.2, 4.0 ns는 4.21 ns에서 이미 실패해 돌리지 않았다.
- GLO-12는 `[GLO-12]` 태그 개수다 (`grep -c GLO-12`로 세면 요약 줄이 더해져 4.5 ns 279, 10 ns 259).
- 상수 FF 최적화는 V4와 같게 움직였다: 4.5 ns에서 적용(GLO-12 278, V4도 같음), 4.3 ns 이하에서 빠짐(GLO-12/45 0, FF 2,103 + ICG 32 = Sequential 2,135, V4 2,103). FF 수가 모든 주기에서 V4보다 정확히 ICG 32개만 많다.
- 런타임은 Genus QoR의 Elapsed 값이다. 4.21 ns의 `cds_syn_runtime`은 05:12 → 06:51로 찍혔는데, 로그 끝에 `exit`이 두 번 있어 합성 종료 뒤 Genus 프롬프트 대기 시간이 포함된 것으로 본다.

**최악 경로 (`20_timing.rpt`, 최악 100 경로)**
| 주기 | Path 1 | ICG gating check |
|---|---|---|
| 4.5 | `r_pc_reg_9` → `u_mcu_top/r_psel_uart_reg/D`, 0 ps | 처음 Path 19 (`g_word[24].u_icg/E`, 1 ps), 100 경로 중 끝점 20개 |
| 4.3 | `uut5/uut6/r_ibrd_reg_0/CKN` → `uut5/uut7/r_rt_reg/D`, 0 ps (하강 에지 시작, 반주기 경로) | **Path 2 (`g_word[31].u_icg/E`, 0 ps)**, 끝점 32개 (word 32개 전부) |
| 4.25 | `r_pc_reg_2` → `uut1/r_regs_reg_12_27/D`, 0 ps | 100 경로 밖 |
| 4.22 | `r_pc_reg_4` → `uut1/r_regs_reg_13_12/D`, 0 ps | 100 경로 밖 |
| 4.21 | `r_pc_reg_8` → `uut1/r_regs_reg_15_4/D`, −6 ps | 100 경로 밖 (위반 100개 모두 `uut1/r_regs` 끝점) |
- V4 4.5 ns의 Path 1은 RAM `r_ram_reg_31_31/E`(enable 핀)였다. V5에서는 이 enable이 ICG E 핀으로 옮겨가 gating check로 나타난다.
- 경계(4.25 ns 이하)에서 주기를 막는 것은 gating check가 아니라 V4와 같은 PC → ROM → 디코드 → 가산기 → 레지스터 파일 경로다 → **H3 지지.** gating check의 정확한 slack은 100 경로 밖이라 리포트에 없다.

**V4와 비교할 때 주의 (측정 간격)**
| | V4 | V5 |
|---|---|---|
| 4.25 ns | 통과, 40,219.542 µm² | 통과, 37,297.152 µm² (−7.3%) |
| 4.22 / 4.21 ns | 미실행 | 통과 / −5.6 ps |
| 4.2 ns | −49.7 ps, 위반 1,487 | 미실행 |
- V4는 0.05 ns 간격, V5는 0.01 ns 간격까지 돌렸다. 같은 격자(0.05 ns)로는 **둘 다 4.25 ns**다. "V5 4.22 vs V4 4.25"의 0.03 ns는 측정 간격 차이일 수 있으므로 이득으로 주장하지 않는다 (주장하려면 V4도 4.22/4.21 ns를 돌려야 함).
- 최상위 `3_SYN`에는 마지막 실행(4.22 ns) 결과가 남아 있다. 10 ns 결과는 `10ns_cg_manual`에 있다.

## 8. 단계별 실행과 상태
| 단계 | 내용 | 상태 |
|---|---|---|
| 0 | V5 폴더 생성, 스크립트 복사 | 완료 (`1_RTL`, `2_SIM`, `3_SYN`, `4_EC`, `5_PNR`). `v4` 태그 푸시 미완료 |
| 1 | 전력 측정 방법 고정 → `V5/power_method.md` | 미착수 |
| 2 | baseline 재측정, V4 값과 대조 | **합성 완료** (`10ns_base` = V4 리포트와 완전 일치). PnR/전력은 V4 문서 값과 비교 |
| 3 | gating 적용 | **완료** (수동 ICG, 6~7장) |
| 4 | 검증: RTL sim → 게이트 sim → EC → post-layout sim | **완료** (모두 PASS, 7장) |
| 5 | PnR과 타이밍 (V4와 같은 조건), 최소 주기 sweep | **10 ns PnR/STA/정적 전력 완료** (7.3~7.5). **합성 sweep 완료, 최소 4.22 ns** (7.8). 활동 기반 전력, 통제 sweep 미착수 |
| 6 | 비교표 V5 열 추가 (V4 대비 %) | 미착수 |
| 7 | 버전 페이지 5칸, `V5/V5_정리.md`, 태그 `v5`, 계획서 갱신 | 미착수 |

### 포트폴리오 문서 (사용자 로컬 docx, 저장소에 없음)
| 문서 | 기준 | 상태 |
|---|---|---|
| 시행착오 캡처 (자동 gating 실행, 대조군) | 6장 | 캡처 완료 |
| `2_FUNCTION_SIM_V5.docx` | V4 `2_FUNCTION_SIM_V4.docx` 형식 | 캡처, 캡션 완료. 그림 3 라벨 오타(`\g_wrod[3]`) 재캡처 필요 |
| `3_SYN_V5.docx` | V4 `3_SYN_V4.docx` 형식 | 그림 18장, 캡션 완료. V4의 최악 경로 확대 2장은 생략(설명은 경로 전체 그림과 경로 리포트 캡션에 포함). V5 추가 그림: 스크립트 변경분, EDFF → DFF + ICG 비교, clock gating 리포트 |
| EC 문서 (합성 EC) | V4 EC 문서 형식 | 캡션 완료 |
| `5_PRE_SIM_V5.docx` | V4 `5_PRE_SIM_V4.docx` 형식 | 캡션 완료. V5 추가: word0/word3 게이트 클럭 |
| `6_PNR_V5.docx` | V4 `6_PNR_V4.docx` 형식 | 캡션 완료 (3-3 클럭 셀 면적 수정본, 3-3b 추가). V5 추가: ICG 위치/크기, CoreSiteDouble 132 |
| PnR EC 문서 | V4 형식 | 캡션 완료 |
| `8_STA_V5.docx` | V4 `8_STA_V4.docx` 형식 | 캡션 완료. V5 추가: clock gating check, ICG upsizing |
| `9_POST_SIM_MAX_V5.docx` | V4 `9_1_POST_SIM_MAX_V4.docx` 형식 | 캡션 9개 완료 (그림 3 재캡처, 그림 8/9 문장 정정 반영) |
| `9_2_POST_SIM_MIN_V5.docx` | V4 MIN 형식 | 캡션 9개 완료 (V4 MIN 수치 비교 없음) |

### 남은 단계에서 볼 점
- 게이트 sim: `2_PRE/run_pre.tcl`이 넷리스트를 가져오는 경로 확인. SDF가 붙으면 ICG 지연만큼 RAM FF 클럭이 늦어 hold 여유가 줄어든다. xrun 로그의 timing violation 확인.
- EC: RTL과 넷리스트 양쪽에 같은 ICG가 있어 자동 gating보다 매칭이 쉬울 것으로 예상(추정). FAIL이면 원인 분류 → 설계 차이가 아님을 증명하는 순서로 기록.
- 최소 주기 sweep: ICG enable(`w_in_apb` 계열)의 clock gating check가 4.25 ns 근처에서 최악 경로가 되는지 (H3). sweep 폴더에는 수정된 `script/`를 같이 복사해야 한다.
- PnR: CTS에서 ICG 32개 뒤 클럭 트리, skew/latency, clock gating setup/hold (H4).
- 전력 측정: (a) 정적, 입력 활동 0.2, 8 ns (V2~V4 열과 비교용), (b) 활동 기반 VCD/SAIF. 계획서는 "842 클럭"이라고 적었지만 V3 값이며 V4/V5는 856이다.

## 9. 위험과 대응
| 예상 문제 | 대응 |
|---|---|
| EC FAIL | 원인 분류(구조 차이 vs 기능 차이), 근거로 증명. 근거 없이 waive 하지 않음 |
| 게이트 sim hold 위반 (ICG 지연) | 위반 경로 확인 후 PnR CTS 결과로 재확인 |
| 전력 개선이 오차 수준 | 전력 분해로 "왜 안 줄었나" 해석. 실패가 아니라 결과로 기록 |
| gating check 때문에 `w_in_apb` 경로 악화 | V5에는 있는 그대로 기록(H3 기각/부분 지지). 개선은 **V5.1로 분리** (사용자 확인 후) |
| 시간 부족 | 게이트 sim → EC → 비교표 순으로 최소 완성. 4 ns PnR, sweep은 생략 가능 |

## 10. 포트폴리오 서술 방향 (사용자와 합의)
- **본문 핵심:** 자동 gating 부작용 발견(GLO-12 258 → 2) → 대조군으로 부작용(+3,813)과 gating 효과(−3,060) 분리 → 수동 ICG로 전환해 변경 하나만 남김 (V4 대비 −13.9%). 표 하나와 막대그래프 하나로 보여준다.
- **보조 (한두 줄):** `dont_use`가 ICG까지 막음, ICG 타입 두 개 중 `TLATNCA` 선택, 테스트벤치 계층 참조 때문에 `r_ram` 이름 유지.
- **기록만 (이 README와 커밋):** POPT-104, TUI-182, module exclude 상속, 재실행.

### 면접 대비 질문
1. clock gating이 왜 전력을 줄이나? 동적 전력(α·C·V²·f)의 어느 항에 작용하나?
2. 정적 분석(활동 0.2)과 활동 기반 분석에서 gating 효과가 다르게 나온 이유는?
3. ICG 셀을 쓰는 이유는? AND 게이트로 클럭을 막으면 안 되는 이유는? (클럭 high 구간에 enable이 바뀌면 glitch. ICG는 latch로 enable을 clk low 동안만 통과시킨다)
4. 자동 clock gating과 수동 ICG의 차이는? 왜 수동으로 바꿨나? (6.2, 6.3의 숫자로 답한다)
5. 결과가 이상하다는 걸 어떻게 알아챘고, 원인을 어떻게 분리했나? (GLO-12 개수 비교, 대조군 설계)
6. gating 후 CTS에서 달라진 점(skew, latency, sink 수)과 그 이유는?
7. clock gating check(setup/hold)는 일반 데이터 경로 타이밍과 무엇이 다른가?
8. RAM에 gating을 넣었을 때 EC에서 무엇이 문제가 될 수 있나? 어떻게 증명했나?
9. 면적 변화를 enable mux(`EDFFHQX1` → `DFFHQX1`)와 ICG 셀 수로 설명하라.

## 11. 진행 기록
- 2026-12-02: V5 폴더 생성(사용자, `21c936c`). 자동 gating 스크립트 추가(`4583ce7`), ICG를 `TLATNCA*`로(`30d78d1`). README 작성, `CLAUDE.md`를 V5 기준으로 갱신(`9b69611`).
- 2026-12-03: 자동 gating 실행 1(POPT-104/TUI-182 중단) → 스크립트 수정(`c60ba3e`) → 실행 2(module exclude 상속으로 gating 0) → inst 단위 exclude(`dc2941a`) → 실행 3(gating 32, FF +258) → A(baseline, V4 일치), B(진단, 원인은 옵션 자체).
- 2026-12-04: 재실행(재현 오차 0), 대조군(`10ns_cg_allexcl`)으로 부작용 분리. 수동 ICG로 전환 결정. `scdatamem.v` 수정(`4fb7c0c`), iverilog/xrun function sim PASS (856 clk). 합성 스크립트를 수동 ICG용으로 정리(사용자 수정), 합성 `10ns_cg_manual`(`698fe15`): GLO-12 258, ICG 32, 셀 면적 19,026.144 (−13.9%). README 갱신.
- 2026-12-04: 포트폴리오 문서 작업. 시행착오 캡처, function sim 문서(V4 형식) 캡션, 합성 문서 `3_SYN_V5.docx` 캡션 18개(리포트 원본과 대조). README에 최악 경로 구간, 합성 시간, check_design, 문서 상태 추가.
- 2026-12-04: 합성 EC PASS(`e010431`, 1,885 points, DLAT 32). PRE 경로 수정(`0374e37`) 후 게이트 sim PASS. PnR(`d5777e7` mmmc), CTS ICG upsizing 확인, PnR EC PASS, Tempus(setup 0.625 / hold 0.002 / gating 1.231 ns), 정적 전력 −38.8%, post sim MAX/MIN PASS. 각 문서 캡션 완료. README 7.1~7.7 추가.
- 2026-12-08: 합성 sweep(사용자 실행, `7ba4db4`, `1652d1a`) 4.5 / 4.3 / 4.25 / 4.22 / 4.21 ns. 통과 최소 4.22 ns (4.21 ns −5.6 ps). 4.3 ns 이하 상수 FF 최적화 빠짐(V4와 같음). gating check는 4.3 ns에서 Path 2, 4.25 ns 이하에서는 최악 100 경로 밖 → H3 지지. README 7.8 추가.

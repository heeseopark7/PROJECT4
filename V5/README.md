# V5 작업 지침: 데이터 RAM clock gating (새 세션은 이 파일부터 끝까지 읽을 것)

이 파일은 V5의 **인수인계 문서이자 진행 기록**이다. 이전 대화가 없어도 여기만 읽으면 이어갈 수 있게 썼다. 사용자와는 **반말**로 대화한다.
- 기준 계획서: `V2/docs/MCU_계획서_V번호수정본.docx` (5장 V5 항목, 6장 비교표, 9장 체크리스트). V5 실행 계획 상세(`V5 실행 계획: 전력/면적 축 실험`)는 사용자가 채팅에 첨부한 문서이며, 핵심 내용은 이 파일 3~5장에 옮겨 두었다.
- 바로 이전 버전(비교 기준) 상세: `V4/README.md`.
- 루트 `CLAUDE.md`의 진행 방식(가이드 우선, 시킨 것만 한다)을 그대로 따른다.

---

## 1. 프로젝트 한 줄 요약
자작 MIPS MCU(단일 사이클 CPU, 명령어 ROM 256 word, 데이터 RAM 32 word(FF 배열), APB 브리지, UART(FIFO), SPI master/slave)를 GPDK045로 RTL부터 GDS까지 구현하고, **버전마다 한 가지만 바꿔** PPA 변화를 측정/해석하는 포트폴리오다.
- 도구: Genus, Conformal, Innovus, Tempus, Xcelium(xrun). **사용자가 학교 서버에서 직접 실행**한다. 이 클라우드 환경에는 EDA 툴이 없다.

## 2. 버전과 폴더
| 폴더 | 내용 | git 태그 |
|---|---|---|
| `V1` | 패드 포함 완성본 | `v1-pad` |
| `V2` | 패드 없는 코어 단독 기준선 | `v2-core` |
| `V3` | 가산기 구조 교체(Kogge-Stone) | `v3` |
| `V4` | 주소 디코드 레지스터화 (V3 기반) | `v4` (사용자 로컬, 아직 미푸시) |
| **`V5`** | **데이터 RAM clock gating (V4 기반)** | `v5` (예정) |
| `V6` | SPI FIFO | 후순위 |

## 3. V5 범위, 결정 사항, 가설
- **D1 (확정): V4 위에서 시작 (누적).** V4에서 병목이 RAM 접근 조합 경로(`w_in_apb`)로 옮겨갔고, V5가 같은 RAM을 건드리므로 서사가 이어진다. **비교 기준은 V4를 V5 플로우로 다시 측정한 값**이다 (V3 대비는 참고용).
- **D2 (확정): A안, RAM clock gating을 Genus 자동 gating으로.** RTL은 바꾸지 않고 합성 옵션만 추가한다. 자동 gating이 RAM에 안 걸리면 수동 ICG(RTL 변경, 사용자 승인 필요) → 그래도 안 되면 C안(utilization/CTS 옵션 sweep)으로 전환하고 이유를 기록한다. B안(RAM 구조 변경)은 하지 않는다.
- **적용 범위:** `scdatamem`(데이터 RAM)만. CPU/UART/SPI/FIFO의 enable FF에는 적용하지 않는다 (변경 하나 원칙).

### 가설과 판정 기준 (결과 보기 전에 고정)
| 가설 | 지지 조건 | 기각/부분 지지 조건 |
|---|---|---|
| H1. 전력이 줄어든다 | 활동 기반 전력에서 V4 대비 유의미한 감소. 감소분이 clock network, sequential에서 나옴 | 감소 없음/증가 (ICG 추가분, 낮은 활동 등) |
| H2. RAM 면적이 줄어든다 (enable mux 제거) | 합성 면적 감소 | ICG 오버헤드로 면적 증가 |
| H3. 타이밍은 크게 변하지 않는다 | 합성 최소 주기(V4 4.25 ns), WNS가 V4와 비슷 | gating check 경로가 새 critical path가 되면 부분 지지 |
| H4. 클럭 트리가 달라진다 | sink/skew/latency 변화를 수치로 설명 가능 | 변화 없음도 결과로 기록 |
- "유의미"의 기준은 baseline 재측정의 재현 오차를 먼저 보고 정한다. 오차 이내 변화는 개선이라고 쓰지 않는다.
- 정적 분석(입력 활동 0.2)에서는 gating 효과가 안 보일 수 있다. 그 자체가 해석 거리다.

## 4. V4 RAM 구조 (바꾸기 전, `V4/TOP/3_SYN` 합성 결과에서 확인)
- RTL `1_RTL/scdatamem.v`: 비동기 읽기, `always @(posedge clk) if (i_we) r_ram[i_addr[6:2]] <= i_wdata;`. 이미 enable 형태라 Genus가 word 단위로 gating을 넣을 수 있는 모양이다.
- 쓰기 enable: `mcu_top.v`에서 `.i_we(w_wmem & ~w_in_apb)`. **V4 병목 `w_in_apb`가 V5에서 ICG enable 핀으로 이어진다** (H3 위험 지점).
- V4 합성 넷리스트(`mapped/mcu_core_top_mapped.v`) `scdatamem` 셀 구성: `EDFFHQX1` 1,024개, 읽기 mux(AOI22 256, NAND3 128, AOI221 128, AO22 128, OR4 32 등), enable 디코드(AND2 계열 약 70).
- `09_..._area.rpt`: `uut3 (scdatamem)` 셀 1,796개, 셀 면적 10,494.954 µm².
- `13_..._gate.rpt`: 칩 전체 `EDFFHQX1` 1,328개 / 11,354.400 µm² (개당 약 8.55 µm², 계산값). RAM 밖 304개는 FIFO/레지스터 블록이다.
- 기대 변화(가설, 결과 아님): word당 ICG 1개(32개), RAM FF 1,024개가 `EDFFHQX1` → 일반 DFF.

## 5. 변경 내용 (합성 스크립트만, RTL 변경 없음)
V5 폴더(`V5/TOP/1_RTL`, `2_SIM`, `3_SYN`)는 사용자가 V4에서 복사해 main에 올렸다. 복사 직후 RTL, SDC(`cons/mcu_core_top.sdc`), `cons/dont_use_45nm.tcl`, `script/syn_mcu_core_top.tcl`이 V4와 동일함을 `diff`로 확인했다.

### 5.1 새 파일 `3_SYN/script/v5_clock_gating.tcl`
```tcl
set_dont_use [get_lib_cells */TLATNCA*] false                        ;# (a) ICG 셀 허용
set_db lp_insert_clock_gating true                                    ;# (b) 자동 gating
set_db lp_clock_gating_min_flops 3                                    ;#     기본값 명시
set_db [get_db modules -if {.name != scdatamem}] .lp_clock_gating_exclude true  ;# (c) RAM만
```
- (a) `dont_use_45nm.tcl`의 `set_dont_use */TLA*`가 ICG 셀까지 막는다. 이 파일은 수정하지 않고, V5 파일에서 ICG 기본형만 다시 허용한다.
- ICG 셀은 라이브러리에서 확인했다 (사용자 실행, `slow_vdd1v0_basicCells.lib`):
  | 타입 (`clock_gating_integrated_cell`) | 셀 | 사이즈 |
  |---|---|---|
  | `latch_posedge` (E, CK) | `TLATNCAX*` | X2, 3, 4, 6, 8, 12, 16, 20 |
  | `latch_posedge_precontrol` (E, SE, CK) | `TLATNTSCAX*` | X2, 3, 4, 6, 8, 12, 16, 20 |
  - 설계에 scan이 없어서 SE 핀이 필요 없는 **`TLATNCA*`만 허용**했다 (사용자 결정). 처음에는 `TLATNTSCA*`로 넣었다가 바꿨다 (커밋 `30d78d1`).
- (c) 속성이 module에 걸리는지, 탑(`mcu_core_top`, `mcu_top`) 직속 FF가 빠지는지는 **Genus 실행으로 확인 필요** (미확인).

### 5.2 `3_SYN/script/syn_mcu_core_top.tcl` diff (V4 대비)
```diff
 107: source -verbose  ./cons/dont_use_45nm.tcl ; ...
+
+# [V5] RAM clock gating. Set V5_CG to 0 for the baseline run (V4 RTL, V5 flow).
+set V5_CG 1
+if {$V5_CG} {
+  source -verbose  ./script/v5_clock_gating.tcl ; # [V5]
+}
 ...
 202: report_timing -nworst 100 -net ...
+report_clock_gating                       > ${RPT_DIR}/21_${TOP_DESIGN}_SYN_cg.rpt ;# [V5]
+report_clock_gating -gated_ff            >> ${RPT_DIR}/21_${TOP_DESIGN}_SYN_cg.rpt ;# [V5]
+report_clock_gating -ungated_ff          >> ${RPT_DIR}/21_${TOP_DESIGN}_SYN_cg.rpt ;# [V5]
```
- 위치 이유: dont_use 다음(그래야 (a)가 덮이지 않음), elaborate 다음(module 객체 존재), `syn_generic` 앞(gating 삽입 시점).
- `V5_CG` 스위치: **0 = baseline(V4 RTL, V5 플로우), 1 = V5.** 두 결과의 차이가 gating 하나가 되게 한다.
- `report_clock_gating`의 `-gated_ff`/`-ungated_ff` 옵션 지원 여부는 **미확인**. 에러가 나면 첫 줄만 남긴다.
- 수정하지 않은 것: SDC, `dont_use_45nm.tcl`, `syn_mcu_pad_top*.tcl`, `tempus_syn.tcl`.
- sweep 폴더(`3_SYN/<주기>/script`)를 만들 때는 위 수정과 새 파일을 같이 복사해야 한다. 안 그러면 gating 없는 결과가 나온다.

## 6. 단계별 실행과 상태
| 단계 | 내용 | 상태 |
|---|---|---|
| 0 | V5 폴더 생성, 스크립트 복사 | 완료 (`1_RTL`, `2_SIM`, `3_SYN`). `4_EC`, `5_PNR`은 아직 없음. `v4` 태그 푸시는 미완료 |
| 0+ | 합성 스크립트 V5 수정 (5장) | 완료 (커밋 `4583ce7`, `30d78d1`) |
| 1 | 전력 측정 방법 고정 → `V5/power_method.md` | 미착수 |
| 2 | baseline 재측정 (`V5_CG 0`), V4 값과 대조 | 미착수 |
| 3 | gating 적용 합성 (`V5_CG 1`), 삽입 수/게이팅 FF 수 기록 | 미착수 |
| 4 | 검증: RTL sim → 게이트 sim → EC → post-layout sim | 미착수 |
| 5 | PnR과 타이밍 (V4와 같은 조건) | 미착수 |
| 6 | 비교표 V5 열 추가 (V4 대비 %) | 미착수 |
| 7 | 버전 페이지 5칸, `V5/V5_정리.md`, 태그 `v5`, 계획서 갱신 | 미착수 |

### 단계 1: 전력 측정 방법 (계획)
- (a) 기존 방식: 정적 분석, 입력 활동 0.2, 8 ns (V2~V4 열과 비교용).
- (b) 활동 기반: 테스트 프로그램 시뮬레이션의 VCD/SAIF를 전력 분석에 적용 (gating 효과 확인용). 어느 단계(RTL/게이트) 활동인지, 어떤 테스트벤치인지 기록하고 baseline과 V5가 같아야 한다.
- 전력을 clock network / sequential / combinational / leakage로 분해해 저장한다.
- 참고: 계획서는 "842 클럭"이라고 적었지만 이는 V3 값이다. V4/V5 RTL의 총 클럭은 **856**이다 (`V4/README.md` 6장).

### 단계 2~3 확인 항목
- baseline(`V5_CG 0`)은 V4 값(계획서 기준: 합성 22,098 µm², 코어 36,848 µm², WNS +0.439 ns, 최소 주기 4.25 ns, 총 856 clk, 정적 전력 0.712 mW, 클럭 sink 1,845)과 대조한다. 어긋나면 원인부터 찾고 다음 단계로 가지 않는다. 이 값들은 이 파일 작성 시점에 로그와 다시 대조하지 않았다.
- V5(`V5_CG 1`) 합성 후:
  1. `log/all.log`에 (a) 줄 "no objects found" 같은 경고가 없는지.
  2. `21_..._cg.rpt`: ICG 32개, 게이팅된 FF 1,024개, RAM 밖에서 게이팅된 FF 0개 (기대값).
  3. `13_..._gate.rpt`: `EDFFHQX1` 1,328 → 약 304, `TLATNCAX*`와 일반 DFF 생성.
  4. `09_..._area.rpt`: `uut3 (scdatamem)` 면적 변화 (V4 10,494.954 µm²).
  5. `20_..._timing.rpt`: 최악 경로 끝점이 ICG enable(clock gating check)인지 (H3).

### 단계 4 미리 알아둘 것
- RTL function sim: RTL이 같으므로 V4와 결과가 같아야 한다 (856 clk). 폴더 복사 확인 용도로 한 번 돌린다.
- 게이트 sim: `slow_vdd1v0_basicCells.v`에 `TLATNCA*` 모델이 있는지 확인. ICG latch 초기 X가 리셋 전 gclk로 퍼지는지 V4와 비교한다.
- EC: RTL(enable FF)과 넷리스트(ICG+DFF) 구조가 다르다. Conformal의 gated clock 모델링 옵션이 필요할 가능성이 크다. V5 합성이 만드는 `fv/.../rtl_to_fv_map.do`를 보고 맞춘다. FAIL이면 원인 분류 → 설계 차이가 아님을 증명하는 순서로 기록하고, 근거 없이 waive 하지 않는다.

## 7. 위험과 대응
| 예상 문제 | 대응 |
|---|---|
| Genus가 RAM에 gating을 안 넣음 | 로그로 이유 확인 → 조건 조정 → 수동 ICG(사용자 승인) → C안 전환, 이유 기록 |
| EC FAIL | 원인 분류(gating 구조 차이 vs 기능 차이), 근거로 증명 |
| 전력 개선이 오차 수준 | 전력 분해로 "왜 안 줄었나" 해석. 실패가 아니라 결과로 기록 |
| gating check 때문에 `w_in_apb` 경로 악화 | V5에는 있는 그대로 기록(H3 기각/부분 지지). 개선은 **V5.1로 분리** (사용자 확인 후) |
| baseline이 V4 값과 불일치 | 툴 버전, 시드, 스크립트 차이 확인. 원인 규명 전 진행 금지 |
| 시간 부족 | 단계 0~2 → 3 → 4 → 6 순으로 최소 완성. 4 ns PnR, 수동 ICG, sweep은 생략 |

## 8. 면접 대비 질문 (V5)
1. clock gating이 왜 전력을 줄이나? 동적 전력(α·C·V²·f)의 어느 항에 작용하나?
2. 정적 분석(활동 0.2)과 활동 기반 분석에서 gating 효과가 다르게 나온 이유는?
3. ICG 셀을 쓰는 이유는? AND 게이트로 클럭을 막으면 안 되는 이유는? (클럭 high 구간에 enable이 바뀌면 glitch. ICG는 latch로 enable을 clk low 동안만 통과시킨다)
4. gating 후 CTS에서 달라진 점(skew, latency, sink 수)과 그 이유는?
5. clock gating check(setup/hold)는 일반 데이터 경로 타이밍과 무엇이 다른가?
6. RAM에 gating을 넣었을 때 EC에서 무엇이 문제가 될 수 있나? 어떻게 증명했나?
7. 면적 변화를 enable mux(EDFF→DFF)와 ICG 셀 수로 설명하라.

## 9. 진행 기록
- 2026-12-02: V5 폴더 생성(사용자, main `21c936c`). 합성 스크립트에 RAM clock gating 옵션 추가(`4583ce7`). 라이브러리 ICG 셀 확인 후 `TLATNCA*`로 변경(`30d78d1`). 이 README 작성, 루트 `CLAUDE.md`를 V5 기준으로 갱신.

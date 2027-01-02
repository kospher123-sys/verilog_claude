# Verilog / SystemVerilog 설계 · 검증 포트폴리오

FPGA(Basys-3) RTL 설계와 SystemVerilog 테스트벤치 작성 기록입니다.
2026-09 시작, 진행 중 · 실습 폴더 35개 · 제출 과제 18건 · Vivado xsim / VCS · Verdi

---

## 대표 작업 6개

### 1. 센서 · UART 통합 시스템 — 최종 프로젝트

스톱워치/시계 + 초음파(HC-SR04) + 온습도(DHT11) + UART 양방향 통신을 **하나의 top module 로 통합**했습니다.
버튼으로도, UART 명령으로도 같은 기능을 제어합니다. RTL 24개 파일, top 아래 19개 블록.

- 코드와 블록 계층: [`showcase/sensor_uart_system`](showcase/sensor_uart_system/) — 인터페이스 표와 19블록 계층 정리
- 원본 Vivado 프로젝트: [`20261030_PORJECT_SENSOT_UART`](20261030_PORJECT_SENSOT_UART/)
- 검증 학습자료 · SR04 시뮬레이션 분석: [`showcase/sensor_uart_system/docs`](showcase/sensor_uart_system/docs/)

### 2. RV32I Single-Cycle CPU — 명령어 103개를 파형으로 검증

직접 설계한 RV32I CPU 위에서 **형식별 시나리오 103개**(R 19 · I 22 · U 3 · B 19 · S 7 · IL 26 · J 7)를
C · 어셈블리로 작성하고, 기계어로 바꿔 VCS 로 돌린 뒤 **Verdi 파형에서 값을 하나씩 대조**했습니다.
**103 / 103 PASS**, 검증 중 `jalr` 목적지 `& ~1` 누락을 찾아 RTL 을 고쳤습니다.

- [`showcase/rv32i_cpu`](showcase/rv32i_cpu/) — RTL · 시나리오 소스 · 마커 · 파형 캡처 · 209장 보고서
- 설계 과정 기록: [`20261203_rv32i`](20261203_rv32i/) — 날짜별 CHANGELOG
- 이어지는 작업: [`20261216_rv32i_multi`](20261216_rv32i_multi/) (멀티 사이클) ·
  [`20261217_rv32i_m_apb`](20261217_rv32i_m_apb/) (APB 버스)

### 3. RV32I + AMBA APB — 멀티 사이클 확장과 SoC 구성

단일 사이클 CPU 를 **5상태 멀티 사이클**로 다시 설계하고, CPU 와 주변장치 사이에
**AMBA APB** 를 넣어 Memory-Mapped I/O 구조로 바꿨습니다. C 펌웨어로 레지스터를
직접 제어해 Basys-3 에서 동작까지 확인했습니다.

담당한 `fnd_controller` 는 **설계와 UVM 검증을 모두 직접** 했습니다 —
지시 테스트 T0~T9 와 제약 랜덤, 회귀 실행 결과 **검사 13,029건 불일치 0건**.
통합 후 생긴 **setup 슬랙 위반(−0.005 ns)** 은 명령어 레지스터(IR)를 넣어
**+0.121 ns, 위반 0건**으로 수렴시켰습니다.

- [`20261216_rv32i_multi`](20261216_rv32i_multi/) — 멀티 사이클 재설계 (FSM 5상태, `pc_en`)
- [`20261217_rv32i_m_apb`](20261217_rv32i_m_apb/) — APB Requester · Completer 3종 (RAM · GPO · GPI)
- [`20261222_rv32i_apb`](20261222_rv32i_apb/) — C 로 레지스터 직접 접근, 보드 동작 확인
- [`20261223_rv32i_apb_soc`](20261223_rv32i_apb_soc/) — SoC 통합, FND 설계 · UVM · 타이밍 수렴,
  [보드 동작 GIF](20261223_rv32i_apb_soc/#보드-동작)

### 4. Dedicated CPU — 같은 문제를 세 가지 구조로

`while(a<10){a++; sum+=a;}` 를 전용 하드웨어(제어 FSM + 데이터패스)로 옮기고,
**레지스터를 어떻게 두는가**를 바꿔가며 세 번 설계했습니다 — 전용 레지스터 2개 → ALU 공유 → register file.

- [`20261201_dedicated_cpu`](20261201_dedicated_cpu/) · [`20261202_dedicated_cpu1`](20261202_dedicated_cpu1/)
- **검증 기록**: [`versions/CHANGELOG.md`](20261202_dedicated_cpu1/versions/CHANGELOG.md) —
  자작 버전과 수업 코드를 시뮬레이션으로 비교(55 / 65 / `z`)하고, 버그를 하나씩 고쳐가며
  **어느 버그가 어느 증상을 만들었는지 분리**한 실험 5단계

### 5. FIFO — RTL 을 직접 설계하고 레퍼런스 모델로 검증

DEPTH 4 FIFO 를 처음부터 작성했습니다. 소프트웨어 큐를 레퍼런스 모델로 두고
wrap-around · 동시 push/pop · 랜덤 1000회를 대조해 **검사 2542건, 불일치 0건**.

- [`20261110_fifo_sv`](20261110_fifo_sv/)
- **설계 리뷰**: [`versions/CHANGELOG.md`](20261110_fifo_sv/versions/CHANGELOG.md) —
  문제점 6건(파라미터 노출, 읽기 타이밍 계약 등)과 `full`(상태) → `ready`(허가) 재설계 계획

### 6. class 기반 테스트벤치 — 수업 코드를 보지 않고 다시 짠 뒤 비교

generator / driver / monitor / scoreboard 구조의 TB 를 **백지에서 다시 작성**하고,
수업 코드와 한 줄씩 비교해 틀린 이유를 정리했습니다. 단순 오류 목록이 아니라
**왜 그렇게 생각했는지**와 **고칠 습관**까지 남겼습니다.

- [`20261106_counter_sv/versions/CHANGELOG.md`](20261106_counter_sv/versions/CHANGELOG.md) —
  변경점 6건이 세 뿌리에서 나왔다는 분석 (선언 ≠ 생성 / 조용히 지나가면 괜찮다 / 장치를 더 두면 안전하다)
- [`20261105_register8_sv/versions/CHANGELOG.md`](20261105_register8_sv/versions/CHANGELOG.md) —
  reference model 로 지연을 다루는 방법, `rand` 를 어디에 붙이는가

> 위 CHANGELOG 들은 **"무엇을 만들었다" 보다 "무엇을 틀렸고 왜 그랬는지"** 를 적은 문서입니다.
> 시간이 하나만 보신다면 2번 또는 3번을 권합니다.

---

## 전체 인덱스

<!-- 이 표는 손으로 관리합니다. tools/gen_docs.py 는 템플릿의 INDEX 치환 표식을 찾아
     표를 다시 만드는데, 자동 생성본은 날짜 범위(~09)와 상태 강조를 표현하지 못하고
     최근 폴더 5개가 meta.py 에 없어 누락됩니다. 그래서 템플릿에서 표식을 뺐고,
     생성기는 README 를 건드리지 않습니다. 표를 고칠 때는 README 와 템플릿을 함께 고치세요. -->

| 날짜 | 폴더 | 주제 | 언어 | 출처 | 상태 | 비고 |
|---|---|---|---|---|---|---|
| 2026-09-30 | [`20260930_gates`](20260930_gates/) | 기본 게이트 (AND/OR/XOR) | V | 수업 | 완성 |  |
| 2026-10-01 | [`20261001_adder`](20261001_adder/) | 반가산기·전가산기 | V | 수업 | 완성 |  |
| 2026-10-02 | [`20261002_adder_fnd`](20261002_adder_fnd/) | 4bit 가산기 + FND 출력 | V | 수업 | 완성 |  |
| 2026-10-06 | [`20261006_adder_fnd_counter`](20261006_adder_fnd_counter/) | 가산기·FND·카운터 통합 | V | 수업 | 완성 |  |
| 2026-10-07 | [`20261007_blk_nblk`](20261007_blk_nblk/) | blocking / non-blocking 대입 실험 + strobe display | V | 혼자 연습 | 미완성 |  |
| 2026-10-07 | [`20261007_counter_10000`](20261007_counter_10000/) | 10000 분주 카운터 | V | 수업 | 완성 |  |
| 2026-10-08 | [`20261008_control`](20261008_control/) | FSM 제어부 (counter_fsm / led_fsm) | V | 수업 | 완성 |  |
| 2026-10-12 | [`20261012_counter_fsm`](20261012_counter_fsm/) | 버튼 디바운스 + FSM 카운터 | V | 수업 | 완성 |  |
| 2026-10-12 | [`20261012_scq_det_mealy`](20261012_scq_det_mealy/) | 시퀀스 검출기 (Mealy / Moore, non-overlap 0101) | V | 수업 | 완성 |  |
| 2026-10-13 | [`20261013_fsm_counter_fnd`](20261013_fsm_counter_fnd/) | FSM·카운터·FND 통합 연습 (4-2 인코더 포함) | V | 혼자 연습 | 미완성 |  |
| 2026-10-14 | [`20261014_stopwtch_watch`](20261014_stopwtch_watch/) | 스톱워치 + 시계 (watch_stopwatch) | V | 수업 + 복습 | 완성 |  |
| 2026-10-15 | [`20261015_uart`](20261015_uart/) | UART 송수신 기본 (tick_gen, rx, tx) | V | 수업 | 완성 |  |
| 2026-10-16 | [`20261016_tb_top`](20261016_tb_top/) | 스톱워치 롤오버 TB 작성 연습 | V | 혼자 연습 | 미완성 |  |
| 2026-10-21 | [`20261021_RAM`](20261021_RAM/) | BRAM IP · FIFO · 8bit 레지스터 | V | 수업 | 완성 |  |
| 2026-10-21 | [`20261021_UART_ASCII_FND`](20261021_UART_ASCII_FND/) | UART 수신 → ASCII 디코드 → FND 출력 | V | 수업 | 완성 |  |
| 2026-10-21 | [`20261021_uart_ascii_MASTER`](20261021_uart_ascii_MASTER/) | UART ASCII 디코더 정리본 | V | 수업 | 완성 |  |
| 2026-10-27 | [`20261027_UART_FIFO_ASCII`](20261027_UART_FIFO_ASCII/) | UART + FIFO + ASCII + 스톱워치 통합 | V | 수업 | 완성 |  |
| 2026-10-28 | [`20261028_sensor`](20261028_sensor/) | SR04 초음파 · DHT11 온습도 센서 제어 | V | 수업 | 완성 |  |
| 2026-10-29 | [`20261029_sensorproject`](20261029_sensorproject/) | 4모듈 통합 TOP (센서 + UART + 시계 + FND MUX) | V | 프로젝트 | 완성 |  |
| 2026-10-30 | [`20261030_PORJECT_SENSOT_UART`](20261030_PORJECT_SENSOT_UART/) | 센서 · UART 통합 시스템 (최종 프로젝트) | V | 프로젝트 | 완성 |  |
| 2026-11-03 | [`20261103_adder_sv`](20261103_adder_sv/) | SystemVerilog 첫 실습 — adder, fork/join | SV | 수업 | 완성 |  |
| 2026-11-05 | [`20261105_register8_sv`](20261105_register8_sv/) | 8bit 레지스터 class 기반 TB | SV | 수업 + 복습 | 완성 |  |
| 2026-11-06 | [`20261106_counter_sv`](20261106_counter_sv/) | counter_256 class TB (3 mode) — TB v1/v2 비교 | SV | 수업 + 복습 | 완성 |  |
| 2026-11-09 | [`20261109_sram_sv`](20261109_sram_sv/) | SRAM (ram_ip_sv) class 기반 TB | SV | 수업 | 완성 |  |
| 2026-11-10 | [`20261110_fifo_sv`](20261110_fifo_sv/) | FIFO RTL 직접 작성 + class TB | SV | 직접 설계 | 완성 |  |
| 2026-11-11 | [`20261111_uart_sv`](20261111_uart_sv/) | UART TX 설계 + class TB (백지 복습 포함) | SV | 수업 + 복습 | 완성 |  |
| 2026-11-18 | [`20261118_textbook_sv`](20261118_textbook_sv/) | SystemVerilog 매크로 실습 — define, 토큰 결합, 문자열화 | SV | 수업 | 완성 |  |
| 2026-11-25 | [`20261125_uvm`](20261125_uvm/) | UART RX UVM TB — analysis_imp_decl, baud 변조(FASTER/NORMAL/SLOWER) 시나리오 | SV | 수업 | 완성 | UVM |
| 2026-12-01 | [`20261201_dedicated_cpu`](20261201_dedicated_cpu/) | Dedicated CPU — sum(1..10) FSM+datapath 설계 (VCS/Verdi 첫 실습) | SV | 수업 + 자작 | 완성 | UVM |
| 2026-12-02 | [`20261202_dedicated_cpu1`](20261202_dedicated_cpu1/) | Dedicated CPU v1/v2 — ALU 공유, register file 구조 비교 | SV | 수업 + 자작 | 진행중 | UVM |
| 2026-12-03~09 | [`20261203_rv32i`](20261203_rv32i/) | RV32I 단일 사이클 CPU — 전 명령 형식 구현, ALU 버그 3건 발견·수정, VCS/Vivado 양쪽 검증, 컴파일러 출력 실행 | SV | 수업 + 자작 | 완료 (검증본 showcase) | UVM |
| 2026-12-16 | [`20261216_rv32i_multi`](20261216_rv32i_multi/) | RV32I 멀티 사이클 CPU — 5상태 FSM, 단계 레지스터, 암묵적 net 오타 디버깅, 누적합 통과 | SV | 수업 + 자작 | 동작 확인 | UVM |
| 2026-12-17~21 | [`20261217_rv32i_m_apb`](20261217_rv32i_m_apb/) | APB 버스 — Requester FSM(IDLE/SETUP/ACCESS), 3단 주소 디코드, Completer 3종(RAM · GPO · GPI), GPI 2단 동기화기 | SV | 수업 | 진행중 | UVM |
| 2026-12-22 | [`20261222_rv32i_apb`](20261222_rv32i_apb/) | APB GPIO 보드 동작 — C 로 레지스터 직접 접근, VCS→Vivado 이식, Basys-3 스위치→LED 확인 | SV · C | 수업 | **보드 확인** | Vivado |
| 2026-12-23~29 | [`20261223_rv32i_apb_soc`](20261223_rv32i_apb_soc/) | RV32I SoC 팀 프로젝트(9조) — Completer 6종 통합. 담당: FND Controller 설계 + FND UVM 검증환경(테스트 18개) + IR 추가로 setup 슬랙 해결 | SV · C | 팀 프로젝트 | 발표 완료 | Vivado · UVM |

- **출처**: `수업` 강의 중 작성 · `복습` 수업 코드를 보지 않고 백지에서 재작성 · `혼자 연습` 설계 개요만 듣고 직접 설계 · `직접 설계` RTL을 처음부터 작성 · `프로젝트` 제출용 통합 과제
- **언어**: `V` Verilog · `SV` SystemVerilog

## 레포 구조

```
<날짜>_<주제>/
├── README.md        설계 개요 · 파일 목록 · 검증 결과 · 배운 점
├── lesson/          수업 중 작성한 코드          (신규 폴더부터 적용)
├── practice/        백지 복습 · 실험 코드         (신규 폴더부터 적용)
├── final/           완성본                      (신규 폴더부터 적용)
├── versions/        수정 이력 + CHANGELOG.md
└── docs/            파형 · 콘솔 캡처 · 블록도

lib/                 다른 프로젝트로 임포트하는 원본 모듈
├── rtl/
└── constraints/
showcase/            완성 프로젝트 스냅샷 (챕터 종료 시 수동 복제)
homework/            수업 제출 과제 발표자료 (슬라이드 이미지 + 텍스트)
docs/
├── module_map.md    모듈 중복 맵 (자동 생성)
└── templates/       README · CHANGELOG 템플릿
tools/               생성·정리 스크립트
```

**2026-10 ~ 2026-11 폴더는 Vivado 프로젝트 구조(`*.srcs/sources_1/new/`)를 그대로 보존합니다.**
2026-12 이후 VCS/Verdi 로 작업한 폴더는 `rtl/ tb/ sim/ versions/ docs/` 구조를 씁니다.
수업 버전과 자작 버전의 구분은 `versions/` 와 그 안의 `CHANGELOG.md` 에 있습니다.

## 기록 규칙

1. **코딩 중** — 코드를 고칠 때마다 `versions/`에 사본을 남기고(`v1_problem` → `v2_fixed`), `versions/CHANGELOG.md`에 4줄(증상 / 원인 / 수정 / 배운 점)을 추가합니다.
2. **코드 차이** — 손으로 쓰지 않고 `tools/gen_diff.ps1`로 diff를 생성해 CHANGELOG에 붙입니다.
3. **챕터 종료 시** — CHANGELOG에서 가치 있는 3~4건을 폴더 `README.md`의 "배운 점"으로 승격하고, 완성 프로젝트를 `showcase/`로 복제합니다.
4. **본문은 한국어, 모듈·신호 이름은 영어 원문**을 유지합니다.

## 참고

- 과제 발표자료: [`homework/`](homework/) — 제출 과제 18건의 슬라이드
- **구조를 왜 이렇게 정했는지**: [`docs/decisions.md`](docs/decisions.md)
- 남은 작업 목록: [`docs/todo.md`](docs/todo.md) (자동 생성)
- 레포 운영 수칙: [`docs/operations.md`](docs/operations.md)
- 모듈 중복 현황: [`docs/module_map.md`](docs/module_map.md)
- 문법·개념 학습 노트는 Notion에 별도 정리 (이 레포는 DUT별 검증 기록 전용)
- Vivado 프로젝트 파일(`.xpr`)과 파형 설정(`.wcfg`)은 커밋하지 않습니다. 재생성은 [`tools/create_project.tcl`](tools/create_project.tcl) 참고.

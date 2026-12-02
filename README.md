# Verilog / SystemVerilog 설계·검증 포트폴리오

FPGA(Basys-3) 기반 RTL 설계와 SystemVerilog class 기반 테스트벤치 작성 실습 기록입니다.
날짜별 폴더에 **설계 기획 → 작성 코드 → 수정 이력 → 배운 점** 순으로 정리합니다.

## 인덱스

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

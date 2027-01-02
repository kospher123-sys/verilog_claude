# 20261223_rv32i_apb_soc — RV32I SoC 팀 프로젝트 (9조)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-23 ~ 12-29 (12/29 발표) |
| 언어 | SystemVerilog · C |
| 상태 | 보드 동작 확인 + UVM 검증 환경 작성 중 |
| 도구 | Vivado · xsim · UVM · Basys-3 |

[`20261222_rv32i_apb`](../20261222_rv32i_apb/) 의 GPO · GPI 구성에 **GPIO · FND · UART** 를 더해
**Completer 6개**를 붙인 SoC 입니다. 4인 팀 프로젝트입니다.

## 역할 분담 (발표자료 p.3)

| 팀원 | 담당 | 내용 |
|---|---|---|
| 팀원 A | CPU · APB | 멀티사이클 CPU 검증, APB 프로토콜 |
| 팀원 B | GPIO | 양방향 GPIO 설계 · 검증, `rv32i_top` 통합 |
| **고근영** | **FND** | **FND Controller 설계, 4-Digit 표시 제어 · 검증, 통합 후 타이밍 수렴(IR 추가)** |
| 팀원 C | UART · FIFO | UART TX/RX, TX/RX FIFO 설계 · 검증 |

제가 설계한 것은 **`rtl/fnd_controller.sv`** 와 **`tb/` 의 FND UVM 검증 환경**,
그리고 **통합 후 setup 슬랙 위반을 해결한 명령어 레지스터(IR) 추가**입니다.
나머지 RTL 은 팀원이 설계했고, 통합 결과를 함께 보관하려고 담아 뒀습니다.

## 메모리 맵

| PSELx | 주소 | 모듈 | 보드 |
|---|---|---|---|
| 0 | `0x1000_0000` | `apb_data_mem` | RAM 256 B |
| 1 | `0x2000_0000` | `apb_gpo` | LD0 ~ LD7 |
| 2 | `0x2000_1000` | `apb_gpi` | SW0 ~ SW7 |
| 3 | `0x2000_2000` | `apb_gpio` | LD8~11 · SW8~11 |
| 4 | `0x2000_3000` | `fnd_controller` | 7-segment |
| 5 | `0x2000_4000` | `apb_uart` | PC 터미널 |

`instr_rom` 이 128 → **1024 워드(4KB)** 로 늘었습니다. 주변장치가 늘면서 펌웨어가 커졌기 때문입니다.

---

# FND Controller — 내 담당

## 구조

```
fnd_controller
├── reg_file          APB 레지스터 (fnd_DDR · fnd_ODR)
├── dp_control_unit   DP 위치 · 점멸 제어
├── fnd_timebase      #(DIV, SCANS) 스캔 타이밍
├── decoder_2x4       자릿수 선택 -> fnd_com
├── mux_4x1           ascii 32bit 중 현재 자릿수 선택
└── ascii_BCD         ASCII -> 7-seg 폰트
```

**GPO · GPI 와 결정적으로 다른 점**이 있습니다.

GPO 는 `ODR` 값을 핀에 그대로 꽂습니다. **버스 쓰기 한 번 = 핀 출력 한 번**입니다.
FND 는 ASCII 를 받아 **자릿수를 돌아가며 폰트로 바꿔 뿌립니다.**
버스 쓰기는 한 번인데 출력은 계속 돌아갑니다 — **상태를 가진 첫 Completer** 입니다.

## 레지스터 맵

| 오프셋 | 레지스터 | 역할 |
|---|---|---|
| `+0x00` | `DDR` | 표시 세트 선택, DP 위치 · 점멸, 전체 소등 |
| `+0x04` ~ | `ODR[0..3]` | 표시할 ASCII. 워드 하나(32bit)가 네 자리 |

`ODR` 4워드를 내부에서 **16바이트(8bit × 16)** 로 저장하고,
각 워드를 4바이트로 쪼개 `AN3` ~ `AN0` 에 매핑합니다.

`DDR` 설정 예:

```
0x0000_0001   세트 1 표시
0x0000_0024   세트 0 의 AN0 과 AN3 에 DP 점등
0x0000_0044   세트 0 의 AN0 에 DP 점멸
0x8000_0000   전체 소등
```

`reg_file` 안에서 `dp_control = {w_DDR[31], w_DDR[6:2]}` 로
**DDR 비트 일부를 떼어 DP · blink 제어선으로** 씁니다 — 레지스터를 늘리지 않고
한 워드 안에 제어를 모은 선택입니다.

## 폰트 — ASCII 를 받는 이유

`ascii_BCD` 가 ASCII 1바이트를 7비트 폰트값으로 바꿉니다.
**공통 애노드** 방식이라 **0 일 때 점등**입니다.

숫자 `0~9` 와 `A~F` 에 더해, 7세그먼트에서 모양이 구분되는 **`H` · `L` · `P` · `U`** 를 지원합니다.

BCD 가 아니라 ASCII 를 입력으로 잡은 덕분에 펌웨어에서 `int2ascii` 한 번이면
숫자든 문자든 같은 경로로 흘려보낼 수 있습니다.

## 검증을 염두에 둔 파라미터

```systemverilog
parameter DIV   = 125_000,  // 10 at tb
parameter SCANS = 200       // 4 at tb
```

실제 스캔 주기(125,000 분주)로 UVM 회귀를 돌리면 끝나지 않습니다.
TB 에서는 `DIV = 10`, `SCANS = 4` 로 **시간을 압축**합니다.

> **설계를 검증이 쓸 수 있게 바꾼 것**입니다. 이 파라미터가 없으면 UVM 테스트 T0~T9 를
> 회귀로 돌릴 수 없습니다.

---

# FND UVM 검증 환경 — 내 담당

팀 프로젝트 발표 이후, 같은 `fnd_controller` 를 대상으로 작성 중인 UVM 환경입니다.

```
tb/
├── fnd_uvm_pkg.sv    모든 클래스를 담는 패키지 (파일 순서 = 의존 순서)
├── fnd_if.sv         APB 인터페이스
├── fnd_item.sv       apb_item
├── fnd_ref_model.sv  레퍼런스 모델
├── fnd_driver.sv     APB SETUP/ACCESS 구동
├── fnd_monitor.sv    버스 · 7-seg 출력 관측
├── fnd_scoreboard.sv 기댓값 대조
├── fnd_env.sv
├── fnd_seq_lib.sv    시퀀스 (27 KB)
├── fnd_test_lib.sv   테스트 T0~T9 + 회귀
└── tb_top.sv
```

## 테스트 T0 ~ T9

| 그룹 | 테스트 | 보는 것 |
|---|---|---|
| t0 리셋 | `reset` · `reset_wr` · `async_reset` | 리셋값, 쓰기 도중 리셋, 비동기 리셋 |
| t1 기본 | `basic` · `bank_cross` · `lane` · `walking` · `unused_bits` · `reset_rewrite` · `proto_viol` | 레지스터 쓰기·읽기, 뱅크 경계, 바이트 레인, 워킹 1, 미사용 비트, 리셋 후 재기록, 프로토콜 위반 |
| t2 | `protocol` | APB SETUP → ACCESS 규약 |
| t3 | `addr` | 주소 디코드 |
| t4 | `set_switch` · `tearing` | 표시 세트 전환, 전환 중 찢김 |
| t5 ~ t8 | `font` · `dp` · `onoff` · `timebase` | 폰트 변환, DP, 전체 소등, 스캔 타이밍 |

`fnd_test_lib.sv` 의 `test_regression` 주석:

> 전체 회귀가 몇 분에 끝나는지가 실무 기준이다.
> 10분을 넘으면 아무도 돌리지 않고, 돌리지 않으면 회귀가 아니다.

**`t4_tearing` 과 `t1_bank_cross` 가 이 DUT 고유의 테스트**입니다.
FND 는 출력이 계속 돌고 있으므로, 표시 세트를 바꾸는 순간 **이전 세트와 다음 세트가 섞인 자리**가
한 프레임 나올 수 있습니다. 상태가 없는 GPO 에는 존재하지 않는 고장 모드입니다.

---

# 타이밍 수렴 — setup 슬랙 위반 (내 담당)

통합 후 구현에서 **100 MHz(10 ns) 제약에 WNS −0.005 ns**, 끝점 하나가 위반했습니다.

## 원인 — IF 와 ID/EX 사이에 경계 레지스터가 없었다

```
PC 출력 → 명령어 ROM → 디코드 → 레지스터 읽기 → ALU → WB 먹스 → 레지스터 쓰기
```

**멀티사이클 CPU인데 이 경로만 단일 사이클처럼 묶여 있었습니다.**
PC 가 바뀌면 명령어부터 뒤쪽 전부가 다시 계산됩니다.

리포트 근거 둘:

- **route 가 지배하는 경로** — 9.779 ns 중 **7.271 ns (74.4 %)** 가 배선 지연.
  로직을 줄여도 효과가 작고 **경로를 끊어야** 합니다
- **명령어 ROM 이 BRAM 이 아니라 LUT 로 합성** — ROM 내용만 바뀌어도 게이트 · 배치 · 배선이 달라집니다

## 해결과 결과

32비트 IR(`instr_q`) 과 `fetch_en` 을 추가해 인출 결과를 담고, 뒤쪽은 `instr_q` 를 보게 했습니다.
같은 `.rom`(217 명령어)으로 전 · 후를 각각 합성 · 구현했습니다.

| | 전 | 후 | 출처 |
|---|---|---|---|
| WNS | −0.005 ns (위반 1건) | **+0.121 ns (위반 0건)** | `timing_summary_routed.rpt` |
| Slice LUT · FF (합성) | 11,796 · 2,701 | 11,800 · 2,703 (**+4 · +2**) | `utilization_synth.rpt` |
| Slice LUT · FF (구현) | 11,739 · 2,738 | 11,732 · 2,742 (**−7 · +4**) | `utilization_placed.rpt` |
| Data path delay | 9.779 ns | 9.862 ns | 발표자료 p.57 |
| └ logic · route | 2.508 (25.6 %) · 7.271 (74.4 %) | 4.033 (40.9 %) · **5.829 (59.1 %)** | 〃 |
| Logic levels | 11 (LUT 8, MUXF7/F8 2) | 20 (**CARRY4 12**, LUT 8) | 〃 |
| 경로 시작 → 끝 | PC → 레지스터 파일 쓰기 | IR → PC | 〃 |

리포트 원본: [`docs/timing/before/`](docs/timing/before/) · [`docs/timing/after/`](docs/timing/after/)

> 자원 수치는 **합성 기준**입니다(발표자료도 `(synth)` 로 표기). 구현 기준으로는 LUT 가 오히려 7 줄었습니다.
> 어느 쪽이든 결론은 같습니다 — **자원을 늘려서 얻은 슬랙이 아닙니다.**

- 자원이 거의 안 늘었는데 슬랙이 좋아짐 → **경로 구조가 바뀐 것**
- route 비중이 한 방향으로 움직임 → 배치 운이 아님
- **logic level 은 늘었는데 빨라짐** — 새 경로 20 레벨 중 12 개가 `CARRY4`(레벨당 0.114 ns).
  logic level 수는 지연의 대리 지표가 아닙니다

> [`20261216_rv32i_multi/versions/CHANGELOG.md`](../20261216_rv32i_multi/versions/CHANGELOG.md) B 절에
> **"명령어 레지스터(IR)가 없는데도 도는 이유"** 로 적어둔 구조가 바로 이 경로입니다.
> 시뮬레이션에서는 `pc_en` 이 PC 를 얼려서 동작했지만, 구현 리포트에서는 위반으로 잡혔습니다.

---

## 회귀 실행 결과

`test_regression` 으로 T0 ~ T9 을 한 번에 돌린 결과입니다 ([`docs/sim/uvm_regression_simulate.txt`](docs/sim/uvm_regression_simulate.txt)).

```
===== SCOREBOARD SUMMARY =====
writes      : 396
read  OK    : 331     ERR : 0
output OK   : 12698   ERR : 0

UVM_FATAL : 0    UVM_ERROR : 0    UVM_WARNING : 0
$finish at 135,160 ns
```

**출력 검사 12,698건 · 읽기 되읽기 331건, 불일치 0건.**
시뮬레이션 시간 135.2 µs — `DIV`/`SCANS` 를 TB 값으로 압축했기에 가능한 길이입니다.

로그에 남은 시퀀스 중 몇 개:

```
T4-1 : set switch must not affect storage
T4-4 : set switch mid-scan (observe tearing)
       switch set 0->1 at ds_sel=0 / 1 / 2 / 3
T5   : ASCII 0x00-0xFF exhaustive (64 x 4 bytes)
T6   : dp_pos 16 x blink_en 2 exhaustive
T6-A : disp_off=1 + blink_en=1 -> off wins
T7-2 : write ODR while off -> new value on resume
T8   : 12 ds_sel transitions observed, interval 10 clocks OK
```

`T4-4` 는 **스캔 중간에 세트를 바꿉니다.** `ds_sel` 0~3 네 지점 각각에서 전환해
찢김이 나는 자리를 전부 훑습니다.

## 파형 캡처

[`docs/waveforms/`](docs/waveforms/) — 10장

| 파일 | 내용 |
|---|---|
| `01_overview` · `02_apb_write_zoom` | 전체 흐름, APB 쓰기 확대 |
| `03_set_switch` · `06_tearing` | 세트 전환, 전환 중 찢김 |
| `04_scan_zoom` · `05_digit_rollover` | 스캔 타이밍, 자릿수 넘어감 |
| `07_font_sets` | 폰트 변환 |
| `odr_map` · `ddr_bits` · `timeline` | 레지스터 맵 · DDR 비트 · 타임라인 |

## 보드 동작

스위치로 모드를 바꿉니다. 셋 다 같은 비트스트림입니다. (2026-12-28)

| Mode 1 — GPIO LED | Mode 2 — FND 카운터 | Mode 3 — UART 루프백 |
|---|---|---|
| ![GPIO LED](docs/board/mode1_gpio_led.gif) | ![FND 카운터](docs/board/mode2_fnd_counter.gif) | ![UART 루프백](docs/board/mode3_uart_loopback.gif) |
| 스위치 입력 실시간 반영 | 10000 카운터 · 리셋 · 부팅 LED 와 FND 초기화 | 4바이트 일괄 · 1글자씩 · 미등록 문자 소등 |

원본 영상(mp4)도 [`docs/board/`](docs/board/) 에 있습니다.

## 펌웨어

| 파일 | 내용 |
|---|---|
| [`sw/fnd_scenario.c`](sw/fnd_scenario.c) | FND 단독 시나리오 |
| [`sw/fnd_scenario_soc.c`](sw/fnd_scenario_soc.c) | 통합 top 에서의 FND 시나리오 |
| [`sw/rv32i_soc.c`](sw/rv32i_soc.c) | SoC 통합 펌웨어 — 구조체 기반 HAL, 스위치로 동작 모드 전환 |

## 발표 자료

`.pptx` 는 `.gitignore` 로 제외돼 있어 **슬라이드를 JPEG 로 변환해** 올렸습니다.

| 자료 | 장수 | 위치 |
|---|---|---|
| 9조 SOC APB 설계 및 검증 (팀 발표, 2026-12-29) | 58장 | [`docs/slides/`](docs/slides/) |

발표 후 보강한 판(2027-01-02)입니다. 53장에서 58장이 됐습니다.

- **FND 2장 추가** — `FND 동작 원리`(ODR 은 무엇을 보일지 / DDR 은 어떻게 보일지), `FND : CPU 연결`
- **FND 검증 2장 재구성** — 검증 항목 5개 표와 시뮬레이션 조건, C 펌웨어 구현(DDR 비트 매크로 · 스캔 주기 지연)
- **트러블슈팅 4장 통합**(p.54~57) — 따로 두던 `docs/slides_timing/` 과 같은 내용이라 합쳤습니다

팀 발표자료에서 팀원 실명이 있던 1 · 3번 슬라이드는 **팀원 A/B/C 로 바꾼 뒤 변환**했습니다.

## 남은 것

- [ ] `tp_rv32i_apb_uvm.sv` — SoC 전체 대상 UVM, 아직 뼈대
- [ ] 합성에서 FF 가 +2 만 늘어난 이유 확인 — 32비트 IR 을 넣었는데 플립플롭이 2개만 늘었다.
      도구가 기존 레지스터와 합쳤는지 확인 필요

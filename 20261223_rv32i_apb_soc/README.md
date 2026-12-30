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
| 김성은 | CPU · APB | 멀티사이클 CPU 검증, APB 프로토콜 |
| 이종혁 | GPIO | 양방향 GPIO 설계 · 검증, `rv32i_top` 통합 |
| **고근영** | **FND** | **FND Controller 설계, 4-Digit 표시 제어 · 검증** |
| 박건대 | UART · FIFO | UART TX/RX, TX/RX FIFO 설계 · 검증 |

이 레포 주인이 설계한 것은 **`rtl/fnd_controller.sv`** 와
**`tb/` 의 FND UVM 검증 환경**입니다. 나머지 RTL 은 팀원 설계이며,
통합 결과를 함께 보관하기 위해 담아 둡니다.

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

# FND Controller (고근영)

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

> **설계를 검증이 쓸 수 있게 바꾼 것**입니다. 이 파라미터가 없으면 UVM 테스트 18개를
> 회귀로 돌릴 수 없습니다.

---

# FND UVM 검증 환경 (고근영)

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
├── fnd_test_lib.sv   테스트 18개 + 회귀
└── tb_top.sv
```

## 테스트 18개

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

## 발표 자료

- [`docs/9조_SOC_APB_설계_및_검증.pptx`](docs/) — 팀 발표자료 53장 (2026-12-29)
- [`docs/트러블슈팅_setup_슬랙.pptx`](docs/) — setup 슬랙 위반 트러블슈팅 4장

## 남은 것

- [ ] FND 펌웨어 C 소스 — 프로젝트 폴더에 없음. 발표자료 p.34~37 에 일부만 있음
- [ ] UVM 회귀 실행 결과 (PASS/FAIL 수) 기록
- [ ] `tp_rv32i_apb_uvm.sv` — SoC 전체 대상 UVM, 아직 뼈대

# sensor_uart_system — 센서 · UART 통합 시스템

> **원본 경로**: `20261030_PORJECT_SENSOT_UART/`
> **복제 날짜**: 2026-12-02
> **읽기 전용 스냅샷** — 수정은 원본 폴더에서만 하고, 이 폴더는 다시 복제하세요.

Basys-3 FPGA에서 **스톱워치/시계 + 초음파·온습도 센서 + UART 양방향 통신**을 하나의 top module로 통합한 최종 프로젝트입니다.
버튼·스위치로도, UART 명령으로도 같은 기능을 제어할 수 있습니다.

| 항목 | 내용 |
|---|---|
| 언어 | Verilog |
| 보드 | Basys-3 (xc7a35tcpg236-1) |
| Top module | `integrated_system_top` |
| RTL 파일 | 24개 (module 정의 40개) |
| 시뮬레이터 | Vivado xsim |

## 인터페이스

| 방향 | 신호 | 설명 |
|---|---|---|
| in | `clk`, `rst`(BTNC) | 100MHz 클럭, 리셋 |
| in | `btnR/L/U/D`, `sw[15:0]` | 버튼 4개, 모드 선택 스위치 |
| in/out | `echo` / `trigger` | HC-SR04 초음파 센서 |
| inout | `dht11_io` | DHT11 온습도 센서 (단선 양방향) |
| in/out | `rx` / `tx` | UART |
| out | `fnd_com[3:0]`, `fnd_font[7:0]`, `led[2:0]` | FND 4자리, 상태 LED |

## 구조

`integrated_system_top`이 19개 블록을 순서대로 묶습니다.

```
integrated_system_top
├─ 1  reset_input_filter  x3        스위치 모드 동기화 / 필터
├─ 2  reset_controller               리셋 소스 선택
├─ 3  btn_debounce  x4               버튼 디바운스 (R/L/U/D)
├─ 4  integrated_control_unit        전체 모드 조정 (SW / UART 명령)
├─ 5  control_unit                   스톱워치 FSM
├─ 6  stopwatch_datapath             스톱워치 카운터
├─ 7  watch_control_unit             시계 FSM (watch_setting_fsm 포함)
├─ 8  watch_datapath_sw2             시계 카운터 (설정 모드 지원)
├─ 9  lap_time                       랩타임 기록
├─ 12 fnd_controller_stopwatch_watch FND 시분할 출력 (bcd, mux, decoder 포함)
├─ 13 watch_fnd_blink                설정 모드 자리 깜빡임
├─ 15 sr04_top                       초음파 거리 측정 (MIN_PERIOD_US = 60_000)
├─ 16 baud_tick_gen_dht11            1us tick 생성 (F_COUNT = 100)
│     dht11_controller               DHT11 프로토콜 (TIMEOUT_US = 150)
├─ 16-A sensor_fnd_controller        센서 값 → FND 10진 변환
├─ 17 uart_fifo_loopback             UART RX/TX + FIFO (uart_rx, uart_tx, fifo)
├─ 18 ascii_decoder                  수신 ASCII → 제어 명령
└─ 19 ascii_sender                   측정값 → ASCII 송신
```

중간의 10 · 11 · 14 · 16-1 블록은 모듈이 아니라 top 안의 MUX 로직입니다 (시간 데이터 MUX, 상태 데이터 24/32bit, 최종 FND 출력 MUX).

## 폴더

```
rtl/           RTL 24개 (top 포함)
tb/            tb_sr04_top.v — 초음파 센서 TB
constraints/   integrated_system_top.xdc
docs/          검증 학습자료, SR04 시뮬레이션 발표 자료
```

원본 폴더(날짜 축)에는 Vivado 프로젝트 구조(`.srcs/`)가 그대로 보존돼 있습니다:
[`../../20261030_PORJECT_SENSOT_UART/`](../../20261030_PORJECT_SENSOT_UART/)

## 시뮬레이션

```tcl
cd showcase/sensor_uart_system
vivado -mode batch -source ../../tools/create_project.tcl -tclargs sensor_uart_system
```

`rtl/`, `tb/` 구조를 인식해 프로젝트를 생성합니다.

## TODO

- [ ] 통합 동작 파형 캡처를 `docs/`에 추가
- [ ] `integrated_system_top` 블록도 (`20261029_sensorproject/docs/TOP_4MODULE_block_v2.drawio` 기반) PNG export
- [ ] 설계 중 겪은 문제·수정 이력 정리

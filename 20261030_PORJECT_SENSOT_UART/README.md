# 20261030_PORJECT_SENSOT_UART — 센서 · UART 통합 시스템 (최종 프로젝트)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-30 |
| 언어 | Verilog |
| 출처 | 프로젝트 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

## 파일

### RTL
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/SR04_sensor.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/ascii_sender.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/baud_tick_gen_dht11.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/baud_tick_gen_sr04.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/btn_debounce.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/control_unit.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/dht11_timeout_period.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/fifo.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/fnd_controller_stopwatch_watch.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/integrated_control_unit.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/integrated_system_top.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/lap_time.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/reset_controller.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/sensor_fnd_controller.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/sr04_top.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/stopwatch.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/uart.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/uart_ascii_decoder.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/uart_rx.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/uart_tx.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/watch_control_unit.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/watch_datapath_sw2.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/watch_fnd_blink.v`
- `20261030_PORJECT_SENSOT_UART.srcs/sources_1/imports/new/watch_setting.v`

### Testbench
- `20261030_PORJECT_SENSOT_UART.srcs/sim_1/imports/new/tb_sr04_top.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

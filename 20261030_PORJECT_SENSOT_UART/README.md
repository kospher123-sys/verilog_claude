# 20261030_PORJECT_SENSOT_UART — 센서 · UART 통합 시스템 (최종 프로젝트)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-30 |
| 언어 | Verilog |
| 출처 | 프로젝트 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

`20261029_sensorproject` 를 다시 정리한 **최종 제출 프로젝트**. 상위 모듈이 `TOP_4MODULE` 에서 `integrated_system_top` 으로 바뀌었고, 리셋·모드 선택·센서 블록이 모듈로 분리됐다.

- 상위 `integrated_system_top` — 19개 블록을 순서대로 묶는다
- 리셋: `reset_input_filter` × 3 + `reset_controller` — 스위치 모드 동기화와 리셋 소스 선택
- 센서: `sr04_top`(`MIN_PERIOD_US = 60_000`), `dht11_controller`(`TIMEOUT_US = 150`), `baud_tick_gen_dht11`(`F_COUNT = 100`)
- 통신: `uart_fifo_loopback`, `ascii_decoder`, `ascii_sender`
- 기능부: `control_unit`, `stopwatch_datapath`, `watch_control_unit`, `watch_datapath_sw2`, `lap_time`
- 표시: `fnd_controller_stopwatch_watch`, `watch_fnd_blink`, `sensor_fnd_controller`

**읽기 좋게 재배치한 판이 [`showcase/sensor_uart_system`](../showcase/sensor_uart_system/) 에 있습니다** — 인터페이스 표와 블록 계층이 정리돼 있다.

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


## 문서 작업

- <!-- TODO: 이진 -> BCD 변환(Double Dabble) 학습 후 2장에 다시 추가. ascii_sender 의 CONVERT 단계가 쓰는 방식 -->
- <!-- TODO: ASM 차트 이미지를 docs/ 에 추가 (수업에서 TX 를 ASM 으로 설계한 것 — 2.2 절) -->
- <!-- TODO: 설계사양_검증계획.md 를 재배치 — 2장(관련 이론)을 뒤로 빼고 "설계 판단(선택지 → 고른 것 → 이유 → 대가)" 을 앞에 둔다 -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

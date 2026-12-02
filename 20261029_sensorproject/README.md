# 20261029_sensorproject — 4모듈 통합 TOP (센서 + UART + 시계 + FND MUX)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-29 |
| 언어 | Verilog |
| 출처 | 프로젝트 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

센서 2종 · UART · 시계/스톱워치 · FND 를 **하나의 TOP 에서 모드 전환**하는 4모듈 통합 설계.

- 상위 `TOP_4MODULE`
- 입력 분기: `btn_controll` → `btn_debouce_block` + `btn_or_ascii` — 버튼과 UART 명령을 같은 제어 신호로 합친다
- 표시 분기: `fnd_mux` → `fnd_mode_mux` + `distance_splitter_4places`(거리) + `hm_tp_splitter_4places`(습도·온도) — 모드마다 다른 값을 4자리로 쪼갠다
- 송신: `tx_sender`, 수신 해석: `RX_ASCII_DECORDER`
- 센서: `SR04_MASTER`(`tick_gen_us_sr04`, `tick_gen_58us_sr04`), `dht11_controller`
- 기능부: `watch_stopwatch` 계층
- 블록도: [`docs/TOP_4MODULE_block_v2.drawio`](docs/TOP_4MODULE_block_v2.drawio)

## 파일

### RTL
- `20261029_sensorproject.srcs/sources_1/imports/counter/btn_debounce.v`
- `20261029_sensorproject.srcs/sources_1/imports/counter/controll_unit_btn.v`
- `20261029_sensorproject.srcs/sources_1/imports/new/SR04_MASTER.v`
- `20261029_sensorproject.srcs/sources_1/imports/new/dht11_unit.v`
- `20261029_sensorproject.srcs/sources_1/imports/new/fnd_controller.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/UART_FIFO_ASCII.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/fifo.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/fnd_controller.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/uart_ascii_decorder.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/uart_datastate.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/uart_loopback_FIFO.v`
- `20261029_sensorproject.srcs/sources_1/imports/sources_1/new/uart_rx.v`
- `20261029_sensorproject.srcs/sources_1/new/RX_ASCII_DECORDER.v`
- `20261029_sensorproject.srcs/sources_1/new/TOP_4MODULE.v`
- `20261029_sensorproject.srcs/sources_1/new/btn_controll.v`
- `20261029_sensorproject.srcs/sources_1/new/fnd_mux.v`
- `20261029_sensorproject.srcs/sources_1/new/tx_sender.v`
- `20261029_sensorproject.srcs/sources_1/new/watch_stopwatch/stopwatch.v`
- `20261029_sensorproject.srcs/sources_1/new/watch_stopwatch/watch.v`
- `20261029_sensorproject.srcs/sources_1/new/watch_stopwatch/watch_stopwatch.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

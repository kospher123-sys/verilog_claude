# 20261029_sensorproject — 4모듈 통합 TOP (센서 + UART + 시계 + FND MUX)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-29 |
| 언어 | Verilog |
| 출처 | 프로젝트 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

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

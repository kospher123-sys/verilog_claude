# 20261028_sensor — SR04 초음파 · DHT11 온습도 센서 제어

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-28 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

## 파일

### RTL
- `20261028_sensor.srcs/sources_1/imports/counter/btn_debounce.v`
- `20261028_sensor.srcs/sources_1/imports/new/UART_FIFO_ASCII.v`
- `20261028_sensor.srcs/sources_1/imports/new/fifo.v`
- `20261028_sensor.srcs/sources_1/imports/new/fnd_controller.v`
- `20261028_sensor.srcs/sources_1/imports/new/uart.v`
- `20261028_sensor.srcs/sources_1/imports/new/uart_ascii_decorder.v`
- `20261028_sensor.srcs/sources_1/imports/new/uart_datastate.v`
- `20261028_sensor.srcs/sources_1/imports/new/uart_loopback_FIFO.v`
- `20261028_sensor.srcs/sources_1/imports/new/uart_rx.v`
- `20261028_sensor.srcs/sources_1/new/SR04_MASTER.v`
- `20261028_sensor.srcs/sources_1/new/dht11_MASTER.v`
- `20261028_sensor.srcs/sources_1/new/dht11_unit.v`
- `20261028_sensor.srcs/sources_1/new/sr04_controll.v`

### Testbench
- `20261028_sensor.srcs/sim_1/new/tb_dht11_cntl.v`
- `20261028_sensor.srcs/sim_1/new/tb_echo_cal.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

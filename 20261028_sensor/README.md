# 20261028_sensor — SR04 초음파 · DHT11 온습도 센서 제어

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-28 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**초음파(HC-SR04) 와 온습도(DHT11) 센서**를 제어한다. 둘 다 전용 타이밍 프로토콜이 있어 us 단위 tick 생성이 필요하다.

- 초음파: `SR04_MASTER` → `echo_debouncer` + `controll_unit_sr04` + `tick_gen_us` / 별도 구현 `sr04_controll` → `trig_controll` + `echo_cal` + `tick_gen_us`
- 온습도: `dht11_MASTER` → `dht11_controller_MASTER`, `dht11_unit` → `dht11_controller` — 단선 양방향 프로토콜
- 통신·표시부는 `20261027_UART_FIFO_ASCII` 에서 가져왔다 (`UART_FIFO_ASCII`, `fifo`, `uart_rx`, `fnd_controller`)
- `ascii_decorder_key` 가 추가됐다 — 키 입력 해석
- TB: `tb_echo_cal`(거리 계산), `tb_dht11_cntl`(프로토콜 타이밍)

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

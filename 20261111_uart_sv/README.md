# 20261111_uart_sv — UART TX 설계 + class TB (백지 복습 포함)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-11 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 복습 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

UART 송신기를 SystemVerilog 로 설계하고 class TB 로 검증한다. **수업 코드를 보지 않고 백지에서 TB 를 다시 짜본 기록**이 함께 있다.

- DUT: `uart_tx_sv.sv` → `uart_tx_top` + `uart_tx_sv` + `uart_tx_tick_gen`
- `uart.sv`(`baud_tick` 포함), `uart_tx.sv` — 이전 Verilog 판
- `tb_uart_sv.sv` — 수업 코드
- `tb_uart_sv_trainig.sv` — 백지에서 다시 짠 판
- driver 가 `start` 를 1클럭만 주고 다음 negedge 에 `tx_data` 를 `x` 로 바꾸는 것이 **DUT 가 start 시점에 데이터를 래치했는지 검증하는 장치**다

## 파일

### RTL
- `20261111_uart_sv.srcs/sources_1/new/uart.sv`
- `20261111_uart_sv.srcs/sources_1/new/uart_tx.sv`
- `20261111_uart_sv.srcs/sources_1/new/uart_tx_sv.sv`

### Testbench
- `20261111_uart_sv.srcs/sim_1/new/tb_uart_sv.sv`
- `20261111_uart_sv.srcs/sim_1/new/tb_uart_sv_trainig.sv`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

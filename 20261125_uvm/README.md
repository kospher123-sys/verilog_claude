# 20261125_uvm — UART RX UVM TB — analysis_imp_decl, baud 변조(FASTER/NORMAL/SLOWER) 시나리오

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-25 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim (UVM) |

## 설계 개요

**UVM 으로 UART RX 를 검증**한다. 직접 만든 class TB 구조를 UVM 의 정해진 계층으로 옮기는 단계.

- DUT: `uart_rx.v` (+ `uart.v`, `uart_datastate.v`)
- `uart_rx_pkg` — baud 파라미터와 `kind_e` enum (`FASTER` · `NORMAL` · `SLOWER`). 보드레이트를 ±5% 틀어 **수신기가 타이밍 오차를 견디는지** 보는 시나리오
- 계층: `uart_rx_sequence` → `uart_rx_driver` / `uart_rx_monitor_in` · `uart_rx_monitor_out` → `uart_rx_agent_in` · `uart_rx_agent_out` → `uart_rx_environment` → `uvm_test_uart`
- `` `uvm_analysis_imp_decl(_in) `` / `(_out)` — scoreboard 가 입력과 출력을 **서로 다른 포트로** 받게 만드는 매크로. 입출력 시점이 다르기 때문에 필요하다
- 시뮬레이터: Vivado xsim (UVM). 원격 서버의 VCS · Verdi 실습과는 별개 폴더다

## 파일

### RTL
- `20261125_uvm.srcs/sources_1/imports/new/uart.v`
- `20261125_uvm.srcs/sources_1/imports/new/uart_datastate.v`
- `20261125_uvm.srcs/sources_1/imports/new/uart_rx.v`

### Testbench
- `20261125_uvm.srcs/sim_1/new/tb_uart_uvm.sv`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW_extra_uart_fifo_uvm`](../homework/HW_extra_uart_fifo_uvm/) — UART_LOOPBACK_FIFO UVM 기반 검증 (VCS)  (매핑 추정)

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

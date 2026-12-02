# 20261125_uvm — UART RX UVM TB — analysis_imp_decl, baud 변조(FASTER/NORMAL/SLOWER) 시나리오

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-25 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim (UVM) |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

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

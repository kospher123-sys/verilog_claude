# 20261027_UART_FIFO_ASCII — UART + FIFO + ASCII + 스톱워치 통합

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-27 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**UART + FIFO + ASCII 디코더 + 스톱워치/시계**를 하나로 묶은 통합 과제. UART 명령으로도, 버튼으로도 같은 기능을 조작할 수 있게 만든다.

- 상위 `UART_FIFO_ASCII` + `baud_tick_gen_framecount`(프레임 단위 tick)
- 통신: `uart_rx`, `uart_datastate`, `uart_loopback_FIFO`, `fifo`(`register_file` + `controll_unit`)
- 해석: `ascii_decorder`
- 기능부: `watch_stopwatch` 계층 전체 (`stopwatch`, `watch`, `watch_counter_adder`, `btn_block`, `fnd_mux_2x1`)
- 표시: `fnd_controller` (`counter_halfsec`, `dot_comparator`, `mux_8x1` 포함 8자리판)
- TB: `tb_tick_gen`

## 파일

### RTL
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/UART_FIFO_ASCII.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/fifo.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/fnd_controller.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/uart_ascii_decorder.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/uart_datastate.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/uart_loopback_FIFO.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/uart_rx.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/watch_stopwatch/btn_debounce.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/watch_stopwatch/controll_unit_btn.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/watch_stopwatch/stopwatch.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/watch_stopwatch/watch.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/watch_stopwatch/watch_counter_adder.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/new/watch_stopwatch/watch_stopwatch.v`
- `20261027_UART_FIFO_ASCII.srcs/sources_1/sources_1/new/fnd_controller.v`

### Testbench
- `20261027_UART_FIFO_ASCII.srcs/sim_1/imports/new/tb_tick_gen.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW09_uart_loopback_fifo`](../homework/HW09_uart_loopback_fifo/) — FIFO + UART_LOOPBACK 설계 및 검증  (매핑 추정)
- [`homework/HW10_uart_fifo_ascii`](../homework/HW10_uart_fifo_ascii/) — UART_FIFO_ASCII 설계 및 검증

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

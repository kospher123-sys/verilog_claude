# 20261021_uart_ascii_MASTER — UART ASCII 디코더 정리본

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-21 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

`20261021_UART_ASCII_FND` 의 ASCII 디코더를 **정리한 판**. 디코더를 독립 모듈로 떼어낸 것이 차이다.

- `uart_ascii_decorder` 안에 `ascii_decorder`
- `uart`, `uart_rx`, `uart_datastate`, `fnd_controller` 는 같다
- TB: `tb_tick_gen`

## 파일

### RTL
- `20261021_uart_ascii_MASTER.srcs/sources_1/imports/counter/fnd_controller.v`
- `20261021_uart_ascii_MASTER.srcs/sources_1/imports/new/uart.v`
- `20261021_uart_ascii_MASTER.srcs/sources_1/imports/new/uart_datastate.v`
- `20261021_uart_ascii_MASTER.srcs/sources_1/imports/new/uart_rx.v`
- `20261021_uart_ascii_MASTER.srcs/sources_1/new/uart_ascii_decorder.v`

### Testbench
- `20261021_uart_ascii_MASTER.srcs/sim_1/imports/new/tb_tick_gen.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

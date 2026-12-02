# 20261021_UART_ASCII_FND — UART 수신 → ASCII 디코드 → FND 출력

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-21 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

UART 로 받은 **ASCII 문자를 숫자로 해석해 FND 에 표시**한다. 통신과 표시를 연결하는 첫 단계.

- 상위 `uart_ascii_fnd`
- `ascii_decorder` — ASCII 코드 → 숫자/명령 변환
- `uart` + `uart_rx` + `uart_datastate`, 표시는 `fnd_controller`
- TB: `tb_uart_ascii_fnd`

## 파일

### RTL
- `20261021_UART_ASCII_FND.srcs/sources_1/imports/counter/fnd_controller.v`
- `20261021_UART_ASCII_FND.srcs/sources_1/imports/new/uart.v`
- `20261021_UART_ASCII_FND.srcs/sources_1/imports/new/uart_datastate.v`
- `20261021_UART_ASCII_FND.srcs/sources_1/imports/new/uart_rx.v`
- `20261021_UART_ASCII_FND.srcs/sources_1/new/ascii_decorder.v`
- `20261021_UART_ASCII_FND.srcs/sources_1/new/uart_ascii_fnd.v`

### Testbench
- `20261021_UART_ASCII_FND.srcs/sim_1/new/tb_uart_ascii_fnd.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

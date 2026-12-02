# 20261021_RAM — BRAM IP · FIFO · 8bit 레지스터

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-21 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**메모리와 FIFO**를 다룬다. Vivado BRAM IP 와 직접 구현한 FIFO 를 모두 써보고, UART 루프백에 FIFO 를 끼워 넣는다.

- `bram_ip` — Vivado BRAM IP 사용
- `fifo` → `register_file` + `controll_unit` (`DEPTH = 4`, `A_BIT_WIDTH = 2`) — 포인터 제어를 제어부로 분리
- `register_8` — 8비트 레지스터
- `uart_loopback_FIFO` — UART 수신 → FIFO → 송신
- TB: `tb_ram`, `tb_fifo`, `tb_tick_gen`

## 파일

### RTL
- `20261021_RAM.srcs/sources_1/imports/new/uart.v`
- `20261021_RAM.srcs/sources_1/imports/new/uart_datastate.v`
- `20261021_RAM.srcs/sources_1/imports/new/uart_rx.v`
- `20261021_RAM.srcs/sources_1/new/bram_ip.v`
- `20261021_RAM.srcs/sources_1/new/fifo.v`
- `20261021_RAM.srcs/sources_1/new/register_8.v`
- `20261021_RAM.srcs/sources_1/new/uart_loopback_FIFO.v`

### Testbench
- `20261021_RAM.srcs/sim_1/imports/new/tb_tick_gen.v`
- `20261021_RAM.srcs/sim_1/new/tb_fifo.v`
- `20261021_RAM.srcs/sim_1/new/tb_ram.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW08_fifo`](../homework/HW08_fifo/) — FIFO 검증

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

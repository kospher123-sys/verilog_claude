# 20261021_RAM — BRAM IP · FIFO · 8bit 레지스터

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-21 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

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

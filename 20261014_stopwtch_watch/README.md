# 20261014_stopwtch_watch — 스톱워치 + 시계 (watch_stopwatch)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-14 |
| 언어 | Verilog |
| 출처 | 수업 + 복습 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

## 파일

### RTL
- `20261014_stopwtch_watch.srcs/sources_1/imports/counter/btn_debounce.v`
- `20261014_stopwtch_watch.srcs/sources_1/imports/counter/controll_unit_btn.v`
- `20261014_stopwtch_watch.srcs/sources_1/imports/counter/fnd_controller.v`
- `20261014_stopwtch_watch.srcs/sources_1/new/stopwatch.v`
- `20261014_stopwtch_watch.srcs/sources_1/new/watch.v`
- `20261014_stopwtch_watch.srcs/sources_1/new/watch_counter_adder.v`
- `20261014_stopwtch_watch.srcs/sources_1/new/watch_stopwatch.v`

### Testbench
- `20261014_stopwtch_watch.srcs/sim_1/imports/new/tb_counter_10000.v`
- `20261014_stopwtch_watch.srcs/sim_1/new/tb_TOP.v`
- `20261014_stopwtch_watch.srcs/sim_1/new/tb_stopwatch.v`
- `20261014_stopwtch_watch.srcs/sim_1/new/tb_stopwatch_top.v`
- `20261014_stopwtch_watch.srcs/sim_1/new/tb_watch_datapath.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW_extra_stopwatch_watch`](../homework/HW_extra_stopwatch_watch/) — STOP WATCH · WATCH

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

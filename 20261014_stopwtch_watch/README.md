# 20261014_stopwtch_watch — 스톱워치 + 시계 (watch_stopwatch)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-14 |
| 언어 | Verilog |
| 출처 | 수업 + 복습 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**스톱워치와 시계를 하나의 보드에서 모드 전환**으로 쓰는 설계. 이전까지 따로 만든 분주기 · 카운터 · FND · 버튼을 전부 합친 첫 통합 과제.

- 상위 `watch_stopwatch` — `btn_block`(버튼 묶음) + `fnd_mux_2x1`(두 모드의 FND 값 선택)
- 스톱워치: `stopwatch` → `stopwatch_datapath` + `lap_block`(랩타임) + `tick_counter_stopwatch` + `tick_gen_100hz_stw`
- 시계: `watch` → `watch_datapath` + `setting_time`(시각 설정) + `tick_counter_watch` + `tick_gen_100hz`
- 자리 연산: `watch_counter_adder` → `watch_adder_datapath` + `count_reg`
- FND: `counter_halfsec`(점 깜빡임) · `dot_comparator` · `digit_splitter_fnd` · `mux_8x1` · `mux_4x4` 로 8자리 처리
- 비트 폭을 파라미터로 분리 (`HOUR_BIT_WIDTH = 5`, `MIN_BIT_WIDTH = 6`, `SEC_BIT_WIDTH = 6`, `MSEC_BIT_WIDTH = 7`)
- TB 5종: `tb_TOP`, `tb_stopwatch`, `tb_stopwatch_top`, `tb_watch_datapath`, `tb_counter_10000`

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

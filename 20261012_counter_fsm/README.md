# 20261012_counter_fsm — 버튼 디바운스 + FSM 카운터

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-12 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->

## 파일

### RTL
- `20261012_counter_fsm.srcs/sources_1/imports/26_AI_CAMP_2/20261007_counter_10000/20261007_counter_10000.srcs/sources_1/new/counter_10000.v`
- `20261012_counter_fsm.srcs/sources_1/imports/26_AI_CAMP_2/20261008_control/20261008_control.srcs/sources_1/new/counter_fsm.v`
- `20261012_counter_fsm.srcs/sources_1/imports/new/adder.v`
- `20261012_counter_fsm.srcs/sources_1/imports/new/controll_unit.v`
- `20261012_counter_fsm.srcs/sources_1/new/btn_debounce.v`
- `20261012_counter_fsm.srcs/sources_1/new/controll_unit_btn.v`

### Testbench
- `20261012_counter_fsm.srcs/sim_1/imports/new/tb_fsm.v`
- `20261012_counter_fsm.srcs/sim_1/new/tb_btn_debounce.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW06_counter_10000_btn`](../homework/HW06_counter_10000_btn/) — Counter10000_btn 설계

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

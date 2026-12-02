# 20261013_fsm_counter_fnd — FSM·카운터·FND 통합 연습 (4-2 인코더 포함)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-13 |
| 언어 | Verilog |
| 출처 | 혼자 연습 |
| 상태 | 미완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

설계 개요만 듣고 혼자 짠 통합 연습. **FSM · 카운터 · FND · 버튼 · 인코더**를 한 폴더에 모았다. 아직 미완성이다.

- `encorder_42` — 4-2 인코더 (`if_else_if` 로 우선순위 구현)
- `fnd_controller`, `btn_debounce`(`BD_PUSH_TIME = 1000`), `controll_unit_btn`, `counter_10000`
- TB: `tb_fsm`, `tb_counter_10000`
- `20261012_counter_fsm` 의 모듈을 가져와 쓰면서 자리수 분리와 인코더를 새로 붙였다

## 파일

### RTL
- `20261013_fsm_counter_fnd.srcs/sources_1/imports/new/adder.v`
- `20261013_fsm_counter_fnd.srcs/sources_1/imports/new/controll_unit.v`
- `20261013_fsm_counter_fnd.srcs/sources_1/imports/sources_1/imports/26_AI_CAMP_2/20261007_counter_10000/20261007_counter_10000.srcs/sources_1/new/counter_10000.v`
- `20261013_fsm_counter_fnd.srcs/sources_1/imports/sources_1/new/btn_debounce.v`
- `20261013_fsm_counter_fnd.srcs/sources_1/imports/sources_1/new/controll_unit_btn.v`
- `20261013_fsm_counter_fnd.srcs/sources_1/new/encorder_42.v`
- `20261013_fsm_counter_fnd.srcs/sources_1/new/fnd_controller.v`

### Testbench
- `20261013_fsm_counter_fnd.srcs/sim_1/imports/new/tb_counter_10000.v`
- `20261013_fsm_counter_fnd.srcs/sim_1/imports/new/tb_fsm.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

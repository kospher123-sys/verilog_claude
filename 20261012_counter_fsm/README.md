# 20261012_counter_fsm — 버튼 디바운스 + FSM 카운터

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-12 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

FSM 카운터에 **버튼 입력**을 붙인다. 실제 버튼은 눌림이 수 ms 동안 떨리므로 디바운스가 없으면 한 번 눌러도 여러 번 입력된다.

- `btn_debounce` — 버튼 떨림 제거
- `controll_unit_btn`, `controll_unit` — 디바운스된 버튼을 받아 카운터 모드 전환
- `counter_fsm` + `counter_10000` 데이터부
- TB: `tb_btn_debounce`(디바운스 단독), `tb_fsm`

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

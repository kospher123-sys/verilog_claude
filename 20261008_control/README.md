# 20261008_control — FSM 제어부 (counter_fsm / led_fsm)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-08 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

카운터와 LED 를 **FSM 제어부로 조작**하는 실습. 데이터부(카운터)는 그대로 두고 제어부만 바꿔 동작을 만든다.

- `counter_fsm` — 카운터 동작 모드를 상태로 관리 (`S1` 등 파라미터 상태 인코딩)
- `led_fsm` — LED 패턴 FSM (`STOP = 2'b00` 등)
- 데이터부는 `counter_10000`(`tick_gen` + `tick_counter` + `data_path`) 재사용
- TB: `tb_fsm`

## 파일

### RTL
- `20261008_control.srcs/sources_1/imports/sources_1/imports/new/adder.v`
- `20261008_control.srcs/sources_1/imports/sources_1/new/counter_10000.v`
- `20261008_control.srcs/sources_1/new/counter_fsm.v`
- `20261008_control.srcs/sources_1/new/led_fsm.v`

### Testbench
- `20261008_control.srcs/sim_1/new/tb_fsm.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW05_fsm`](../homework/HW05_fsm/) — LED_FSM 설계 및 FPGA 검증

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

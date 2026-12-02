# 20261012_scq_det_mealy — 시퀀스 검출기 (Mealy / Moore, non-overlap 0101)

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
- `20261012_scq_det_mealy.srcs/sources_1/imports/new/counter_fsm.v`
- `20261012_scq_det_mealy.srcs/sources_1/new/controll_unit.v`
- `20261012_scq_det_mealy.srcs/sources_1/new/nonoverlap_0101detec.v`
- `20261012_scq_det_mealy.srcs/sources_1/new/nonoverlap_0101detec_moore.v`
- `20261012_scq_det_mealy.srcs/sources_1/new/scq_det_mealy.v`

### Testbench
- `20261012_scq_det_mealy.srcs/sim_1/new/tb_seq_det_mealy.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW05_0101pattern_detect`](../homework/HW05_0101pattern_detect/) — 0101 Pattern Detect & BTN_DEBOUNCE 설계

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

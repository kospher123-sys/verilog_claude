# 20261007_counter_10000 — 10000 분주 카운터

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-07 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

100MHz 클럭을 1초로 분주해 **10000까지 세는 카운터**. 분주기와 카운터를 분리하는 구조를 익힌다.

- `counter_10000` 상위에 `tick_gen`(`F_COUNT = 10_000_000`) → `tick_counter` → `data_path`
- tick 을 만드는 쪽과 그 tick 을 세는 쪽을 나누면, 주기를 바꿀 때 파라미터 하나만 고치면 된다
- TB: `tb_counter_10000`, `tb_counter_4`

## 파일

### RTL
- `20261007_counter_10000.srcs/sources_1/imports/new/adder.v`
- `20261007_counter_10000.srcs/sources_1/new/counter_10000.v`

### Testbench
- `20261007_counter_10000.srcs/sim_1/imports/new/tb_counter_4.v`
- `20261007_counter_10000.srcs/sim_1/new/tb_counter_10000.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW03_counter`](../homework/HW03_counter/) — Counter 설계 및 FPGA 검증  (매핑 추정)

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

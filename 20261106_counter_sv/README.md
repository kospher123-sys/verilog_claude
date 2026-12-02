# 20261106_counter_sv — counter_256 class TB (3 mode) — TB v1/v2 비교

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-06 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 복습 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

256 카운터를 class 기반 TB 로 검증한다. **같은 DUT 에 TB 를 두 번 짜서 비교**한 것이 이 폴더의 핵심이다.

- DUT: `counter_256.sv` — `rst` · `mode` · `run_stop` · `clear` 입력, 8비트 `counter` 출력
- `tb_counter256_sv.sv` — 기본 class TB
- `tb_counter_3mod.sv` — 3가지 모드를 돌리는 TB
- [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 에 **자작 TB 와 수업 코드의 차이 6건**과 그중 발견된 문제점이 정리돼 있다

## 파일

### RTL
- `20261106_counter_sv.srcs/sources_1/new/counter_256.sv`

### Testbench
- `20261106_counter_sv.srcs/sim_1/new/tb_counter256_sv.sv`
- `20261106_counter_sv.srcs/sim_1/new/tb_counter_3mod.sv`

### 버전 기록 (`versions/`)
- `versions/counter_256_3mod_v1.sv`
- `versions/tb_counter256_sv_v1_problem.sv`
- `versions/tb_counter256_sv_v2_fixed.sv`
- `versions/tb_counter_3mod_v1_wip.sv`

수정 이유와 배운 점은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 참고.

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW14_counter_256`](../homework/HW14_counter_256/) — COUNTER_256 (3-MODE) SystemVerilog TB 설계 및 검증

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

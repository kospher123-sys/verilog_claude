# 20261103_adder_sv — SystemVerilog 첫 실습 — adder, fork/join

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-03 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**SystemVerilog class 기반 TB 의 첫 실습.** 지금까지 모듈로만 짠 TB 를 generator / driver / monitor / scoreboard 클래스로 나눈다.

- DUT: `adder.sv` (단순 가산기 — TB 구조 학습이 목적이라 DUT 는 간단하게)
- `tb_adder_sv.sv` — `adder_interface` + `transaction` · `generator` · `driver` · `monitor` · `scoreboad` · `environment` 기본형
- `tb_adder_fork.sv` — 같은 구조에 `fork...join` 적용. 여러 컴포넌트를 동시에 돌리는 방법
- `tb_homework.sv` — 과제용
- `tb_adder_fork.v` — 클래스 이름 뒤에 `_` 를 붙인 사본 (같은 이름 충돌을 피하려고 둔 것으로 보인다)

## 파일

### RTL
- `20261103_adder_sv.srcs/sources_1/new/adder.sv`

### Testbench
- `20261103_adder_sv.srcs/sim_1/new/tb_adder_fork.sv`
- `20261103_adder_sv.srcs/sim_1/new/tb_adder_fork.v`
- `20261103_adder_sv.srcs/sim_1/new/tb_adder_sv.sv`
- `20261103_adder_sv.srcs/sim_1/new/tb_homework.sv`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW12_fork_join`](../homework/HW12_fork_join/) — Fork-Join 사용예시

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

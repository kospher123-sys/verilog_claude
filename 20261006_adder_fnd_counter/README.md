# 20261006_adder_fnd_counter — 가산기·FND·카운터 통합

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-06 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

`20261002_adder_fnd` 의 `adder.v` 를 그대로 가져와 **카운터 쪽 검증을 보강**한 폴더.

- RTL 은 `20261002_adder_fnd` 와 같은 `adder_fnd` 계층 (가산기 + `fnd_controller`)
- TB: `tb_adder_fnd_800hz`, `tb_counter_4` — 자리 순번 카운터와 800Hz 분주를 따로 본다

## 파일

### RTL
- `20261006_adder_fnd_counter.srcs/sources_1/imports/new/adder.v`

### Testbench
- `20261006_adder_fnd_counter.srcs/sim_1/imports/new/tb_adder_fnd_800hz.v`
- `20261006_adder_fnd_counter.srcs/sim_1/imports/new/tb_counter_4.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW03_adder_fnd`](../homework/HW03_adder_fnd/) — 8-bit Full Adder BCD 설계 및 FPGA 검증 (확장)  (매핑 추정)

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

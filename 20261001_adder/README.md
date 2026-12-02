# 20261001_adder — 반가산기·전가산기

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-01 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

가산기를 계층적으로 쌓는 실습. 반가산기부터 시작해 4비트 가산기까지 **아래에서 위로** 조립한다.

- `half_adder` → `full_adder` → `full_adder_4` → `adder`
- 각 단계의 캐리 연결이 핵심. 상위 모듈은 하위 모듈을 인스턴스만 하고 자체 논리를 갖지 않는다

## 파일

### RTL
- `20261001_adder.srcs/sources_1/new/adder.v`

### Testbench
- `20261001_adder.srcs/sim_1/new/tb_adder.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW01_8bit_adder`](../homework/HW01_8bit_adder/) — 8-bit Adder 설계

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

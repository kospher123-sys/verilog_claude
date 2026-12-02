# 20261105_register8_sv — 8bit 레지스터 class 기반 TB

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-05 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 복습 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

8비트 레지스터를 **class 기반 TB 로 검증**한다. `20261103_adder_sv` 의 구조를 상태가 있는 DUT 에 적용하는 단계.

- DUT: `register8.sv`
- TB: `tb_egister8.sv` — `reg_interface` + `transaction` · `generator` · `driver` · `monitor` · `scoreboad` · `enviroment`
- 수업 코드를 보지 않고 다시 짠 판이 [`versions/tb_egister8_mine.sv`](versions/tb_egister8_mine.sv) 에 있다 ([`versions/CHANGELOG.md`](versions/CHANGELOG.md))

## 파일

### RTL
- `20261105_register8_sv.srcs/sources_1/new/register8.sv`

### Testbench
- `20261105_register8_sv.srcs/sim_1/new/tb_egister8.sv`

### 버전 기록 (`versions/`)
- `versions/tb_egister8_mine.sv`

수정 이유와 배운 점은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 참고.

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW11_environment_mailbox`](../homework/HW11_environment_mailbox/) — generator · interface · transaction · mailbox · environment 사용예시  (매핑 추정)

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

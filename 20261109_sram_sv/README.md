# 20261109_sram_sv — SRAM (ram_ip_sv) class 기반 TB

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-09 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

SRAM 을 class 기반 TB 로 검증한다. 메모리는 **쓴 값을 나중에 읽어 확인해야** 하므로 scoreboard 가 기대값을 따로 보관해야 한다.

- DUT: `ram_ip_sv.sv`
- TB: `tb_ram_sv.sv` — `ram_inreface` + `transaction` · `generator` · `driver` · `monitor` · `scorboad` · `enviroment`
- 과제 발표자료([`homework/HW15_ram_sv`](../homework/HW15_ram_sv/))에 **TB 버전 1 과 2 의 scoreboard 기대값 비교 방식 차이**가 정리돼 있다

## 파일

### RTL
- `20261109_sram_sv.srcs/sources_1/new/ram_ip_sv.sv`

### Testbench
- `20261109_sram_sv.srcs/sim_1/new/tb_ram_sv.sv`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW15_ram_sv`](../homework/HW15_ram_sv/) — RAM TB 버전 1 vs 버전 2 — Scoreboard 기대값 비교 방식

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

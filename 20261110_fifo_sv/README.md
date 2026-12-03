# 20261110_fifo_sv — FIFO RTL 직접 작성 + class TB

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-10 |
| 언어 | SystemVerilog |
| 출처 | 직접 설계 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**FIFO RTL 을 SystemVerilog 로 직접 작성**하고 TB 까지 짠다. 앞선 폴더들은 DUT 가 주어졌지만 여기서는 설계부터 한다.

- DUT: `fifo_sv.sv` → `register`(저장) + `controll`(포인터·full/empty 판정) 으로 분리
- `tb_fifo_sv.sv`, `tb_MASTER_fifo.sv` — `fifo_interface` + class 컴포넌트 일식
- full · empty 경계와 포인터 되돌기(wrap)가 검증 대상

## 파일

### RTL
- `20261110_fifo_sv.srcs/sources_1/new/fifo_sv.sv`

### Testbench
- `20261110_fifo_sv.srcs/sim_1/new/tb_MASTER_fifo.sv`
- `20261110_fifo_sv.srcs/sim_1/new/tb_fifo_sv.sv`
- `20261110_fifo_sv.srcs/sim_1/new/tb_master_fifo.v`

## 검증 결과

**레퍼런스 모델 대조 (2026-12-03, iverilog 12.0)** — 소프트웨어 큐를 기준으로 매 사이클 `pop_data`·`full`·`empty` 비교

| 테스트 | 결과 |
|---|---|
| 가득 채우기 · 넘치게 push · 전부 빼기 · 빈 상태 pop | 통과 |
| wrap-around 교대, 동시 push+pop (빈/중간/가득), 랜덤 1000회 | 통과 |
| **합계** | **검사 2542건, 불일치 0건** |

발견된 문제점 6건과 v2 재설계 계획은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 에 있습니다.

<!-- TODO: Vivado 파형 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW16_fifo_sv`](../homework/HW16_fifo_sv/) — FIFO SystemVerilog 검증

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

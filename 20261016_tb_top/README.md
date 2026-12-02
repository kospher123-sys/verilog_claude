# 20261016_tb_top — 스톱워치 롤오버 TB 작성 연습

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-16 |
| 언어 | Verilog |
| 출처 | 혼자 연습 |
| 상태 | 미완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

스톱워치의 **롤오버(자리 넘침) 동작만 떼어 TB 를 짜보는 연습**. 설계는 `20261014_stopwtch_watch` 에서 가져왔고 TB 작성이 목적이다. 미완성.

- RTL: `stopwatch` 계층 일부 (`stopwatch_datapath`, `lab_block`, `tick_counter_stopwatch`, `tick_gen_100hz_stw`)
- TB: `tb_stopwatch_rollover` — `TICK_COUNT = 4` 로 tick 을 줄여 롤오버를 빨리 유도한다
- `lab_block` 은 `20261014_stopwtch_watch` 의 `lap_block` 과 기능이 같다. 두 모듈의 차이 42줄은 **전부 식별자 이름 변경**(`lap_msec` → `lab_msec`, `LAP` → `LAB` 등)이고 논리는 동일하다

## 파일

### RTL
- `20261016_tb_top.srcs/sources_1/imports/stopwatch_rollover_test/controll_unit_btn.v`
- `20261016_tb_top.srcs/sources_1/imports/stopwatch_rollover_test/stopwatch.v`

### Testbench
- `20261016_tb_top.srcs/sources_1/imports/stopwatch_rollover_test/tb_stopwatch_rollover.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

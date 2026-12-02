# 20261118_textbook_sv — SystemVerilog 매크로 실습 — define, 토큰 결합, 문자열화

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-18 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

SystemVerilog **매크로 문법** 실습. `define` 으로 반복되는 코드를 줄이는 방법을 확인한다.

- `macro_demo.sv` 하나
- `` `SHOW(v) `` — `` `" `" `` 로 인자를 문자열화해 변수명과 값을 함께 출력
- `` `MSG(s) `` — `` `\`" `` 로 이스케이프된 따옴표를 만든다
- `` `FF(n) `` — `` `` `` (토큰 결합) 으로 `n_d` · `n_q` 두 신호를 한 번에 선언

## 파일

### RTL
- `20261118_textbook_sv.srcs/sources_1/new/macro_demo.sv`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

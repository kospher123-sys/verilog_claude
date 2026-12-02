# 20261007_blk_nblk — blocking / non-blocking 대입 실험 + strobe display

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-07 |
| 언어 | Verilog |
| 출처 | 혼자 연습 |
| 상태 | 미완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

**blocking(`=`) 과 non-blocking(`<=`) 대입의 차이**를 직접 확인하기 위한 실험 폴더. 설계 개요만 듣고 혼자 짠 코드다.

- `blk_nblk` — 두 대입 방식을 같은 조건에 두고 결과가 갈리는 것을 본다
- `_strobe_display` — `$strobe` 로 같은 타임스텝에서 값이 언제 확정되는지 관찰
- `tb_blk_nblk`, `tb_adder`

## 파일

### RTL
- `20261007_blk_nblk.srcs/sources_1/imports/new/adder.v`
- `20261007_blk_nblk.srcs/sources_1/new/blk_nblk.v`

### Testbench
- `20261007_blk_nblk.srcs/sim_1/imports/new/tb_adder.v`
- `20261007_blk_nblk.srcs/sim_1/new/_strobe_display.v`
- `20261007_blk_nblk.srcs/sim_1/new/tb_blk_nblk.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

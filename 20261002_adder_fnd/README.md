# 20261002_adder_fnd — 4bit 가산기 + FND 출력

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-10-02 |
| 언어 | Verilog |
| 출처 | 수업 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

4비트 가산기 결과를 **FND(7-segment) 4자리에 시분할 출력**한다. 숫자를 자리별로 쪼개고 자리를 빠르게 돌려 동시에 켜진 것처럼 보이게 하는 구조.

- 상위: `adder_fnd` — 가산기 + FND 컨트롤러 결합
- `fnd_controller` 내부: `clk_div_800hz`(시분할 클럭) → `counter_4`(자리 순번) → `decoder_2x4`(자리 선택) / `digit_splitter`(천·백·십·일 분리) → `mux_4x1`(자리 값 선택) → `BCD`(7-segment 패턴)
- TB 4종: `tb_adder_fnd`, `tb_adder4_fnd`, `tb_adder_fnd_800hz`, `tb_counter_4` — 상위부터 분주기까지 단계별로 검증

## 파일

### RTL
- `20261002_adder_fnd.srcs/sources_1/imports/new/adder.v`
- `20261002_adder_fnd.srcs/sources_1/new/fnd_controller.v`

### Testbench
- `20261002_adder_fnd.srcs/sim_1/new/tb_adder4_fnd.v`
- `20261002_adder_fnd.srcs/sim_1/new/tb_adder_fnd.v`
- `20261002_adder_fnd.srcs/sim_1/new/tb_adder_fnd_800hz.v`
- `20261002_adder_fnd.srcs/sim_1/new/tb_counter_4.v`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

<!-- TODO -->

## 과제 발표자료

- [`homework/HW01_adder_fnd`](../homework/HW01_adder_fnd/) — 8-bit Full Adder BCD 설계 및 FPGA 검증

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

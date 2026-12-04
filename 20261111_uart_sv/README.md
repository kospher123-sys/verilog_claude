# 20261111_uart_sv — UART TX 설계 + class TB (백지 복습 포함)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-11-11 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 복습 |
| 상태 | 완성 |
| 시뮬레이터 | Vivado xsim |

## 설계 개요

UART 송신기를 SystemVerilog 로 설계하고 class TB 로 검증한다. **수업 코드를 보지 않고 백지에서 TB 를 다시 짜본 기록**이 함께 있다.

- DUT: `uart_tx_sv.sv` → `uart_tx_top` + `uart_tx_sv` + `uart_tx_tick_gen`
- `uart.sv`(`baud_tick` 포함), `uart_tx.sv` — 이전 Verilog 판
- `tb_uart_sv.sv` — 수업 코드
- `tb_uart_sv_trainig.sv` — 백지에서 다시 짠 판
- driver 가 `start` 를 1클럭만 주고 다음 negedge 에 `tx_data` 를 `x` 로 바꾸는 것이 **DUT 가 start 시점에 데이터를 래치했는지 검증하는 장치**다

## 파일

### RTL
- `20261111_uart_sv.srcs/sources_1/new/uart.sv`
- `20261111_uart_sv.srcs/sources_1/new/uart_tx.sv`
- `20261111_uart_sv.srcs/sources_1/new/uart_tx_sv.sv`

### Testbench
- `20261111_uart_sv.srcs/sim_1/new/tb_uart_sv.sv`
- `20261111_uart_sv.srcs/sim_1/new/tb_uart_sv_trainig.sv`

## 검증 결과

<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드
![파형](docs/wave_01.png)
-->

## 배운 점

**1. task 시그니처는 "내가 무엇을 바꾸는지" 에 대한 약속이다**

수업 판의 `uart_receive` 는 `tr_out` 의 필드 4개를 채우면서 그중 1개만 인자로 드러낸다.
호출부만 보고 `tr_out.stop_bit_error = 0` 을 추가하면 **task 가 계산한 값이 조용히 덮인다.**
인자 일부만 내놓고 나머지를 멤버로 쓰는 게 가장 나쁘다 — 없는 것보다 거짓 정보가 해롭다.

**2. 형태를 바꾸는 DUT 는 monitor 가 역변환한다**

`tr_in.tx_data`(보낸 값)와 `tr_out.tx_data`(복원한 값)가 같은 이름인 것은 **비교 대상이라서**다.
직렬 대 직렬로 비교하면 "몇 번째 비트가 틀렸다" 는 알아도 "어떤 데이터가 틀렸다" 는 모른다.
8비트로 되돌려 비교해야 **데이터 정확성과 프로토콜 타이밍이 분리**된다.
`20261105_register8_sv` 는 scoreboard 가 DUT 를 **모사**했고(정방향), 여기는 monitor 가
**역함수**를 썼다(역방향) — 형태가 바뀌면 monitor, 타이밍만 바뀌면 scoreboard다.

**3. "더 간단한 코드" 와 "더 적게 검사하는 코드" 는 다르다**

백지 판이 119줄 짧은 이유의 일부는 설계가 아니라 **stop bit · frame time 검사 누락**이었다.

→ 전체 비교와 문답은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md)

---

- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

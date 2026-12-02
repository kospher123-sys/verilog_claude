# 20261202_dedicated_cpu1 — Dedicated CPU: ALU 공유에서 Register File 구조로

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-02 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 자작 |
| 상태 | 진행중 |
| 시뮬레이터 | VCS + Verdi (원격 서버) |

## 설계 개요

[`20261201_dedicated_cpu`](../20261201_dedicated_cpu/) 와 같은 `sum(1..10)` 문제를, **레지스터를 어떻게 둘 것인가** 를 바꿔가며 다시 설계합니다.

| 버전 | 레지스터 구조 | 요지 |
|---|---|---|
| `dedicated_cpu1.sv` | `register` 모듈 2개 인스턴스 (`U_REG_A`, `U_REG_SUM`) | 12/01 의 구조를 모듈명만 `reg_a` → `register` 로 정리 |
| `dedicated_cpu2.sv` | `register_file` 1개 (`[1:3]`, 2-read / 1-write) | 레지스터를 **파일로 묶고 주소(`ra0`/`ra1`/`wa`)로 지정**. CPU 설계의 실제 방식 |
| `versions/dedicated_cpu1_1_jajak.sv` | `register` (`ram[0:3]`) 자작 | register file 구조를 수업 코드 보지 않고 직접 구현해 본 것 |

`register_file` 방식의 핵심은 **ALU 와 레지스터의 연결을 주소로 바꾼다**는 점입니다.
`a` 와 `sum` 이 각각 전용 레지스터와 전용 mux 를 갖는 대신, 하나의 파일 안 다른 주소에 들어가고
control FSM 이 state 마다 `ra0` / `ra1` / `wa` 를 지정합니다.

## 파일

### RTL
- `rtl/dedicated_cpu1.sv` — 레지스터 2개 버전
- `rtl/dedicated_cpu2.sv` — register file 버전 **(실제로 컴파일·실행된 유일한 버전)**

### Testbench
- `tb/tb_cpu1.sv` — `dedicated_cpu2` 를 DUT 로 인스턴스

### 빌드 / 실행
- `sim/makefile` — `SRC_ex = ./rtl/*2.sv` → **`dedicated_cpu2.sv` 만 컴파일된다**

### 버전 기록 (`versions/`)
- `dedicated_cpu1_1_jajak.sv` — register file 구조 자작안 (top module 명 `dedicated_cpu1_1`)
- [`versions/CHANGELOG.md`](versions/CHANGELOG.md) — **자작 버전과 수업 코드의 차이, 발견된 문제점**

## 검증 결과

```
out =         55
$finish called from file "./tb/tb_cpu1.sv", line 24.
$finish at simulation time               360000
```

`dedicated_cpu2.sv` 기준입니다. 전체 로그: [`docs/sim.log.txt`](docs/sim.log.txt)

**전 버전 실측 (2026-12-03, iverilog 12.0)** — 자세한 내용은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 의 D 섹션

| 버전 | 결과 |
|---|---|
| `rtl/dedicated_cpu1.sv` | 55 정답 |
| `rtl/dedicated_cpu2.sv` | 55 정답 |
| `versions/dedicated_cpu1_1_jajak.sv` (자작) | `z` — 동기 읽기로 FSM 이 출력 state 에 도달하지 못함 |
| `20261201/versions/dedicated_cpu1_v0_two_alu.sv` (자작) | 65 — ALU 2개를 조합으로 이어 붙여 `+10` 초과 |

<!-- TODO: Verdi 파형 캡처 (register_file 의 ra0/ra1/wa 전환과 rd0/rd1) -->

## 배운 점

<!-- TODO -->

---

- 모듈 중복 확인: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

# 20261201_dedicated_cpu — Dedicated CPU: sum(1..10) FSM + Datapath

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-01 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 자작 |
| 상태 | 완성 |
| 시뮬레이터 | VCS + Verdi (원격 서버) |

## 설계 개요

C 코드 한 조각을 **전용 하드웨어(dedicated datapath + control FSM)** 로 옮기는 실습입니다.

```c
int a = 0, sum = 0;
while (a < 10) { a = a + 1; sum = sum + a; }
out = sum;          // 55
```

제어부(`control_unit`)는 5-state Moore FSM 으로 각 문장을 한 state 에 대응시키고,
데이터부(`data_path`)는 mux · register · ALU · 비교기로 그 제어신호를 받아 동작합니다.

| state | 대응 C 문장 | 하는 일 |
|---|---|---|
| S1 | `int a = 0, sum = 0` | `aload`, `sumload` 로 두 레지스터에 0 적재 |
| S2 | `while (a < 10)` | `lt` 를 보고 S3(계속) 또는 S5(종료)로 분기 |
| S3 | `a = a + 1` | ALU 로 `a+1` 계산해 `reg_a` 에 적재 |
| S4 | `sum = sum + a` | ALU 로 `sum+a` 계산해 `reg_sum` 에 적재 |
| S5 | `out = sum` | `out_sel` 로 `sumreg_q` 를 출력에 연결 |

## 파일

### RTL
- `rtl/dedicated_cpu0.sv` — 1단계. `sum` 없이 `while(a<10) a=a+1; out=a` 만 구현한 4-state 버전
- `rtl/dedicated_cpu1.sv` — 2단계. `sum` 누적 추가. **ALU 1개를 공유**하고 `alusrc_sel` 로 ALU 의 b 입력을 `32'b1`(증가용) / `sumreg_q`(누적용) 중에 고른다

### Testbench
- `tb/tb_cpu0.sv` — `dedicated_cpu1` 을 DUT 로 인스턴스. rst 10ns 후 해제, 350ns 뒤 `out` 출력

### 빌드 / 실행
- `sim/makefile` — VCS 컴파일 + simv 실행 + Verdi 기동
  - `SRC_ex = ./rtl/*1.sv` → **`dedicated_cpu1.sv` 만 컴파일된다** (`dedicated_cpu0.sv` 는 제외)
  - `make comp` → `make sim` → `make verdi`

### 버전 기록 (`versions/`)
- `dedicated_cpu1_v0_two_alu.sv` — ALU 를 2개 쓴 초기 자작안 (`U_ALU` + `U_ALU_SUM`). 로컬 폴더에 파일로 남아 있지 않아 대화 기록에서 복원
- `dedicated_cpu1_v1_earlier.sv` — `dedicated_cpu1.sv` 의 이전 저장본 (`.bak`)

버전 간 차이와 배운 점은 [`../20261202_dedicated_cpu1/versions/CHANGELOG.md`](../20261202_dedicated_cpu1/versions/CHANGELOG.md) 에 날짜 순으로 정리.

## 검증 결과

```
out =         55
$finish called from file "./tb/tb_cpu0.sv", line 24.
$finish at simulation time               360000
```

전체 로그: [`docs/sim.log.txt`](docs/sim.log.txt) · 컴파일 로그: [`docs/comp.log.txt`](docs/comp.log.txt)

<!-- TODO: Verdi 파형 캡처를 docs/ 에 추가 (state 전이 + areg_q/sumreg_q 누적) -->

## 배운 점

<!-- TODO -->

---

- 모듈 중복 확인: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

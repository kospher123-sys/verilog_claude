# CHANGELOG — Dedicated CPU 버전 기록

`sum(1..10)` 을 전용 하드웨어로 구현하면서 거친 버전들과, **자작 버전 vs 수업 코드** 비교 기록입니다.
12/01 폴더의 버전도 같은 흐름이라 여기에 모았습니다.

## 버전 계보

| 버전 | 위치 | 레지스터 구조 | 컴파일됨? | 결과 |
|---|---|---|---|---|
| cpu0 | `20261201/rtl/dedicated_cpu0.sv` | `reg_a` 1개 (a only) | ✗ (makefile glob `*1.sv`) | — |
| cpu1 v0 (자작) | `20261201/versions/dedicated_cpu1_v0_two_alu.sv` | `reg_a` 2개, **ALU 2개** | ✗ (파일로 저장 안 됨) | — |
| cpu1 v1 | `20261201/versions/dedicated_cpu1_v1_earlier.sv` | `reg_a` 2개, ALU 1개 공유 | ✗ (`.bak`) | — |
| **cpu1 v2** | `20261201/rtl/dedicated_cpu1.sv` | `reg_a` 2개, ALU 1개 공유 | **O** | **out = 55** |
| cpu1 (12/02) | `20261202/rtl/dedicated_cpu1.sv` | `register` 2개, ALU 1개 공유 | ✗ (glob `*2.sv`) | — |
| cpu1_1 (자작) | `20261202/versions/dedicated_cpu1_1_jajak.sv` | `register` (`ram[0:3]`) | ✗ (glob `*2.sv`) | — |
| **cpu2** | `20261202/rtl/dedicated_cpu2.sv` | `register_file` (`[1:3]`) | **O** | **out = 55** |

> makefile 의 `SRC_ex` 가 `./rtl/*1.sv` (12/01) · `./rtl/*2.sv` (12/02) 라서,
> 각 날짜에 **한 파일만 컴파일**되었습니다. 나머지 버전은 **문법 검사조차 거치지 않았습니다.**

---

## A. 자작 register file (cpu1_1) vs 수업 register file (cpu2) — 2026-12-02

### 발견된 문제점 (자작 버전, 컴파일되지 않아 드러나지 않았던 것들)

**1. `rd0` / `rd1` 의 폭 불일치**

```systemverilog
// dedicated_cpu1_1_jajak.sv  —  data_path 안
logic [1:0] rd0, rd1;              // ← 2비트로 선언

// 같은 파일  —  register 모듈의 포트
output logic [31:0] rd0,           // ← 32비트
output logic [31:0] rd1
```

32비트 출력이 2비트 네트에 연결됩니다. 상위 30비트가 잘려 나가고, `assign out = (out_sel) ? rd1 : 32'hz;`
도 2비트 값을 32비트 출력에 올립니다. 수업 코드(`cpu2`)는 `logic [31:0] rd0, rd1;` 입니다.

**2. 리셋 범위가 레지스터 파일을 다 덮지 않는다**

```systemverilog
if(rst) begin
    ram [2] <= 0;
    ram [3] <= 0;        // ram[0], ram[1] 은 초기화되지 않음 → x
end
```

`ram` 은 `[0:3]` 로 선언돼 있는데 2·3번만 리셋합니다. `ra0` / `ra1` 이 0 이나 1 을 가리키면 x 가 전파됩니다.
`rd0` · `rd1` 자체도 리셋 분기에서 할당되지 않아 reset 직후 x 입니다.

**3. 읽기가 동기식이라 1클럭 늦는다**

```systemverilog
// 자작: 읽기도 always_ff 안 → 레지스터 출력
rd0 <= ram[ra0];
rd1 <= ram[ra1];

// 수업: 읽기는 조합 → 같은 사이클에 보인다
assign rd0 = (ra0) ? register_file[ra0] : 32'd0;
assign rd1 = (ra1) ? register_file[ra1] : 32'd0;
```

control FSM 이 "이번 state 에서 주소를 주면 이번 state 에서 값이 보인다"를 가정하고 짜여 있으면,
동기 읽기는 state 하나만큼 어긋납니다.

**4. 주소 0 의 상수-0 처리가 없다**

수업 코드는 `register_file` 을 `[1:3]` 로 선언하고 `ra == 0` 일 때 `32'd0` 을 반환합니다.
덕분에 **리셋이 아예 필요 없고** (`always_ff @(posedge clk)` 에 rst 가 없습니다), "0" 이라는 상수를
레지스터를 쓰지 않고 얻습니다. RISC-V 의 `x0` 와 같은 방식입니다.
자작 버전은 `ram[0:3]` 전체를 실제 저장소로 두고 리셋으로 0 을 만들려 했습니다.

### 내가 잘못 알고 있던 개념

<!-- TODO: 위 1~4 중 어디가 "몰라서" 였고 어디가 "실수" 였는지 구분해서 작성 -->

### 고칠 코딩 습관

<!-- TODO -->

---

## B. ALU 2개 → ALU 1개 공유 (cpu1 v0 → v2)

초기 자작안(`dedicated_cpu1_v0_two_alu.sv`)은 ALU 를 2개 두었습니다.

```systemverilog
alu U_ALU     (.a(areg_q),     .b(32'd1),     .alu_result(alu_result));      // a + 1
alu U_ALU_SUM (.a(alu_result), .b(sumreg_q),  .alu_result(alu_sum_result));  // (a+1) + sum
```

최종본은 ALU 1개에 `alusrc_sel` mux 를 붙여, b 입력을 `32'b1` 과 `sumreg_q` 중에 고릅니다.
S3 와 S4 가 서로 다른 state 이므로 같은 ALU 를 시간으로 나눠 쓸 수 있습니다.

### 짚어볼 점

`U_ALU_SUM` 의 `a` 가 `alu_result`(= `areg_q + 1`) 입니다. S4 가 실행되는 시점에 `areg_q` 는
이미 S3 에서 증가된 값이므로, `alu_sum_result` 는 `sum + a + 1` 이 됩니다.
의도가 `sum + a` 였다면 입력이 어긋난 것입니다.

<!-- TODO: 이 버전을 실제로 돌려본 적이 없으므로 확인 필요. 돌려보고 결과를 여기에 기록 -->

### 내가 잘못 알고 있던 개념

<!-- TODO -->

---

## C. 발견된 그 외 문제점

**1. `dedicated_cpu1.sv` (12/02) — `alusrc_sel` 중복 선언**

```systemverilog
input  logic         alusrc_sel,                                      // 114행: 1비트 포트
...
logic [31:0] alu_result,asrc_mux, areg_q,alusrc_mux,alusrc_sel;       // 121행: 32비트로 재선언
```

같은 이름이 포트와 지역 변수로 두 번 선언돼 있고 폭도 다릅니다.
makefile 의 glob 이 이 파일을 제외했기 때문에 **에러가 한 번도 표시되지 않았습니다.**

**2. 파일명과 module 명 불일치**

- `20261202/tb/tb_cpu1.sv` 안의 module 명은 `tb_cpu0` 입니다
- `20261201/tb/tb_cpu0.sv` 안의 module 명도 `tb_cpu0` 이고, DUT 는 `dedicated_cpu1` 입니다

VCS 는 파일명을 보지 않으니 동작에는 문제가 없지만, 나중에 두 날짜의 TB 를 같이 컴파일하면
module 명이 충돌합니다.

**3. 컴파일되지 않는 버전이 `rtl/` 에 섞여 있다**

`rtl/` 안의 파일 중 glob 에 걸리지 않는 것은 검증 대상이 아닙니다.
`versions/` 로 내리거나 makefile 의 `SRC_ex` 를 파일 목록으로 바꾸는 것이 안전합니다.

### 고칠 코딩 습관

<!-- TODO -->

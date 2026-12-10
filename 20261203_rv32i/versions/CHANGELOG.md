# CHANGELOG — RV32I R-type ALU 검증

2026-12-03. **경곗값 시나리오 설계 → ALU 버그 3건 발견 → 수정 → 재검증** 까지의 기록입니다.

---

## A. 시나리오 설계 — 경곗값을 어떻게 골랐나

과제는 "이 설계로 가능한 연산을 시뮬레이션해 보라" 였다. 지원 연산은 R-type 10개뿐이므로
**어떤 입력을 넣어야 각 연산이 실제로 검증되는가** 가 설계 문제였다.

### 먼저 발견한 제약 — 지금 초기값으로는 절반이 검증되지 않는다

`register_file` 의 초기값이 `x_i = i` 라 **전부 작은 양수**다. 그 상태에서는

| 구분 안 되는 쌍 | 이유 |
|---|---|
| SLT / SLTU | 양수끼리는 부호 있는 비교와 없는 비교의 결과가 같다 |
| SRA / SRL | 양수는 산술 시프트와 논리 시프트의 결과가 같다 |
| 시프트량 마스킹 | `x_i` 최대가 31 이라 32 이상을 넣을 수 없다 |

**`SUB` 로 `-1` 을 먼저 만들어야** 나머지가 드러난다. 그리고 비트 패턴(`0x00FF55AA` 등)은
1~31 에서 만들 수 없으므로 **초기값을 테스트용으로 바꿔야** 했다.

### 그래서 초기값을 TB 로 옮겼다

RTL 의 `initial` 블록은 시나리오마다 값이 달라져야 하는데 RTL 안에 박혀 있으면
**테스트할 때마다 RTL 을 고치게 된다.** TB 에서 계층 접근으로 주입하도록 바꿨다.

```systemverilog
DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[2] = 32'd31;        // 시프트량 31
DUT...register_file[3] = 32'd32;        // 시프트량 32 (마스킹 확인용)
DUT...register_file[4] = 32'hffff5555;  // 비트 연산 in2
DUT...register_file[5] = 32'hffffffff;  // 시프트 대상 (-1)
DUT...register_file[6] = 32'h00ff55aa;  // 비트 연산 in1
DUT...register_file[7] = -32'h01;       // 비교 대상 (-1)
```

### 입력 선택의 근거

| 연산 | 입력 | 왜 이 값인가 |
|---|---|---|
| ADD | `0xFFFFFFFF + 1` | 오버플로 경계. RISC-V 는 예외 없이 wrap 한다 |
| SLL/SRL/SRA | 시프트량 **1 / 31 / 32** | 1=기본, 31=최대 유효값, **32=마스킹 확인** |
| SRA | 대상이 `0xFFFFFFFF` | 음수여야 산술/논리 시프트가 갈린다 |
| SLT/SLTU | `-1 < 0` | 같은 비트를 부호 있게/없게 읽으면 **정반대 결과** |
| XOR/OR/AND | `0x00FF55AA` vs `0xFFFF5555` | **(0,0) (0,1) (1,0) (1,1) 네 조합 전부** 포함 |

비트 연산은 자리 간 간섭이 없어 입력 조합이 4가지뿐이다. 그래서 **이 한 쌍으로 커버리지 100%** 다.
(사실 기본 초기값 `x5=5`, `x6=6` 만으로도 네 조합이 전부 나온다. 위 패턴의 장점은
**파형에서 눈으로 읽기 쉽다**는 것이지 커버리지가 아니다)

### `rd` 를 전부 다르게 준 이유

처음 표에서는 15개 명령이 모두 `rd = x8` 이었다. 그러면 **다음 명령이 앞 결과를 덮어써서**
끝났을 때 마지막 결과만 남는다. 파형에서 `WD` 를 사이클마다 추적해야 한다.
`rd` 를 `x8`~`x22` 로 나누니 **끝나고 레지스터 파일만 보면 15개가 한눈에** 들어온다.

### 최종 명령어

```systemverilog
instr_rom[ 0] = 32'h00128433;   // ADD  x8,  x5, x1    0xFFFFFFFF + 1
instr_rom[ 1] = 32'h401284b3;   // SUB  x9,  x5, x1    0xFFFFFFFF - 1
instr_rom[ 2] = 32'h00129533;   // SLL  x10, x5, x1              << 1
instr_rom[ 3] = 32'h003295b3;   // SLL  x11, x5, x3              << 32
instr_rom[ 4] = 32'h0003a633;   // SLT  x12, x7, x0    -1 < 0
instr_rom[ 5] = 32'h0003b6b3;   // SLTU x13, x7, x0    0xFFFFFFFF < 0
instr_rom[ 6] = 32'h00434733;   // XOR  x14, x6, x4
instr_rom[ 7] = 32'h0012d7b3;   // SRL  x15, x5, x1              >> 1
instr_rom[ 8] = 32'h0032d833;   // SRL  x16, x5, x3              >> 32
instr_rom[ 9] = 32'h0022d8b3;   // SRL  x17, x5, x2              >> 31
instr_rom[10] = 32'h4012d933;   // SRA  x18, x5, x1              >>> 1
instr_rom[11] = 32'h4032d9b3;   // SRA  x19, x5, x3              >>> 32
instr_rom[12] = 32'h4022da33;   // SRA  x20, x5, x2              >>> 31
instr_rom[13] = 32'h00436ab3;   // OR   x21, x6, x4
instr_rom[14] = 32'h00437b33;   // AND  x22, x6, x4
```

인코딩 형식: `funct7[31:25] | rs2[24:20] | rs1[19:15] | funct3[14:12] | rd[11:7] | 0110011`

![명령어 인코딩 표](../docs/instruction_encoding_table.png)

---

## B. 발견한 ALU 버그 3건 — 수정 전 결과

시나리오를 돌리자 **15개 중 6개가 명세와 달랐다.** 원인은 3가지였고, 그 3가지가 6개 결과로 나타났다.

### 1. 시프트량이 하위 5비트로 마스킹되지 않음

```systemverilog
alu_result = in1 << in2;     // 수정 전 — in2 전체(32비트)를 시프트량으로 사용
```

RISC-V 는 `rs2[4:0]` 만 쓴다. 시프트량 32 는 `32 & 31 = 0` 이므로 **원본 그대로**여야 하는데,
32비트 전체를 쓰면 `0xFFFFFFFF << 32 = 0` 이 된다.

### 2. `>>>` 가 산술 시프트가 아님

```systemverilog
alu_result = in1 >>> in2;    // 수정 전
```

SystemVerilog 의 `>>>` 는 **왼쪽 피연산자가 signed 일 때만** 산술 시프트다.
`in1` 은 `logic [31:0]` 이라 unsigned 이므로 **논리 시프트로 동작**했다. SRL 과 결과가 같았다.

### 3. `<` 가 부호 있는 비교가 아님

```systemverilog
alu_result = (in1 < in2);                        // 수정 전 — unsigned 비교
alu_result = (unsigned'(in1) < unsigned'(in2));  // SLTU — 캐스트가 아무 역할도 안 함
```

`-1 < 0` 이 `0xFFFFFFFF < 0` 으로 계산돼 **0** 이 나왔다. **SLT 와 SLTU 가 완전히 동일하게 동작**했다.

### 수정 전 결과

| reg | 연산 | 명세 | 수정 전 |
|---|---|---|---|
| x11 | SLL `<<32` | `ffffffff` | `00000000` |
| x12 | SLT | `00000001` | `00000000` |
| x16 | SRL `>>32` | `ffffffff` | `00000000` |
| x18 | SRA `>>>1` | `ffffffff` | `7fffffff` |
| x19 | SRA `>>>32` | `ffffffff` | `00000000` |
| x20 | SRA `>>>31` | `ffffffff` | `00000001` |

**세 버그 모두 "작은 양수만 넣으면 절대 안 보이는" 종류다.**
경곗값을 설계하지 않았다면 전부 통과했을 것이다.

---

## C. 수정 후 — 전부 명세와 일치

```systemverilog
alu_result = in1 << in2[4:0];                    // 하위 5비트만
alu_result = in1 >> in2[4:0];
alu_result = signed'(in1) >>> in2[4:0];          // 산술 시프트
alu_result = (signed'(in1) < signed'(in2));      // 부호 있는 비교
```

![ALU 검증 결과](../docs/wave_alu_results.png)

**15개 전부 RISC-V 명세와 일치했다.**

---

## D. 리셋 중에 레지스터 파일이 써진다 (미수정)

교수님이 "리셋 중에 값이 업데이트되는 게 이상하다" 고 지적한 지점이다.

`register_pc` 에는 리셋이 있어 **PC 는 0 에 고정된다 — 즉 PC 는 문제가 아니다.**
그런데 PC 가 0 에 묶여 있으니 `instr_rom[0]` 이 계속 디코드되고, `rv32i_control_unit` 은
순수 조합 회로라 `rst` 를 모른다. 그래서 **`rf_we = 1` 이 리셋 내내 유지**된다.

![리셋 중 제어 신호](../docs/wave_reset_issue.png)

리셋을 35ns 로 늘려 재현한 결과:

```
 time  rst  pc        instr      rf_we WA  WD        x7
    5   1   00000000  006283b3    1     7  0000000b  00000007
   15   1   00000000  006283b3    1     7  0000000b  0000000b   <- 리셋 중에 써짐
   25   1   00000000  006283b3    1     7  0000000b  0000000b   <- 매 클럭 반복
```

**`register_file` 에 리셋을 넣는 것은 답이 아니다.** RISC-V 명세상 리셋 후 `x1`~`x31` 은
**정의되지 않는다.** 31×32 = 992개 플립플롭에 리셋을 배선하는 비용도 크다. 실제 CPU 는
register file 을 리셋하지 않고 부팅 코드가 초기화한다.

고쳐야 할 것은 **"리셋 중에 쓰기를 일으키지 않는 것"** 이고, 막는 위치가 선택지다.

| | 위치 | 성격 |
|---|---|---|
| (a) | `register_file` 에 `rst` 추가 | 저장소가 스스로 방어 |
| (b) | `rv32i_datapath` 에서 `rf_we & ~rst` | 배선 단계 게이팅 |
| (c) | `rv32i_control_unit` 에 `rst` 입력 | **제어부가 "지금은 실행 안 함" 을 결정** |

**(c) 를 택할 생각이다.** 이유는 **나중에 반복될 문제**이기 때문이다 — store 명령(S-type)과
데이터 메모리가 붙으면 똑같은 일이 메모리에서 일어난다. register file 은 어차피 부팅 코드가 덮지만
**메모리는 복구할 수 없다.** 쓰기를 일으키는 제어 신호가 늘어날 테니 막는 곳도 한 군데로 모으는 게 맞다.

---

## 남은 작업

- [ ] 리셋 중 쓰기 차단 — (c) 제어부에서 `rf_we` 게이팅
- [ ] 보강 시나리오: `x0` 에 쓰기, `rs == rd`, 시프트량 0 과 33 → 짤 때 볼 것은 E 섹션

---

## F. 기초 개념 학습에서 나온 설계 이해 (2026-12-03)

명령어 인코딩·표기법·메모리 개념을 따로 정리하면서, **이 설계에서 왜 그렇게 썼는지**가
설명된 것들만 옮겼다.

> 용어 정의와 일반 지식(진법 표기, 인코딩 유도, pseudo-instruction, 어셈블러·툴체인,
> LUT/Artix-7 자원)은 개인 학습 노트에 따로 정리했다 —
> [노션: RISC-V / CPU 설계 기초 학습 정리](https://app.notion.com/p/2-1-40d213b592d280b2828ac5208ddd36d6)

### F-1. `instr_addr[31:2]` 는 관점 변환이다

이 한 줄이 무엇을 하는지 제대로 몰랐다.

```systemverilog
assign instr = instr_rom[instr_addr[31:2]];
```

**두 개의 서로 다른 단위가 만나는 지점이다.**

| | 단위 | 값 |
|---|---|---|
| PC (아키텍처 관점) | **바이트** 주소 | 0, 4, 8, 12 … |
| `instr_rom` (구현 관점) | **32비트 워드** 인덱스 | 0, 1, 2, 3 … |

RV32I 명령어는 4바이트이고 메모리는 바이트 단위로 주소가 붙으므로 PC 는 4씩 증가한다.
배열은 워드 단위라 1씩 증가한다. `>> 2` 가 그 변환이다.

**ISA 가 바이트 주소를 요구하는 것**이고, 워드 배열은 **내 구현 선택**이다. 둘의 단위가
다른 게 정상이고, 변환을 빼먹으면 명령어 4개 중 1개만 실행된다.

### F-2. LUT ROM 은 크기가 아니라 타이밍 때문이다

E 섹션의 "16칸은 시뮬레이션용" 과 별개로, **조합 읽기여야 하는 이유**가 따로 있다.

단일 사이클은 **한 클럭에 fetch→decode→execute→writeback 전부**가 전제다.
BRAM 은 동기 읽기라 fetch 에 한 클럭이 붙고, 그 전제가 깨진다.

**어제 `20261202_dedicated_cpu1` 에서 register file 을 동기 읽기로 만들어 멈춘 것과 같은 뿌리다.**
그때는 "읽기가 한 클럭 늦으면 같은 사이클에 ALU 가 못 쓴다" 였고, 여기서는 instruction memory 다.
**조합 읽기 / 동기 읽기 선택이 사이클 구조를 결정한다.**

### F-3. reset vector 0 은 ISA 요구가 아니라 내 선택

```systemverilog
if (rst) pc_q <= 32'd0;     // <- 이 값이 reset vector
```

**RISC-V 명세상 reset vector 는 implementation-defined 다.** 0 을 쓴 건 가장 단순해서다.
실제로 Linux 가 도는 보드나 QEMU 의 virt 머신은 보통 `0x8000_0000` 을 쓴다 — 하위 주소
공간을 주변장치 레지스터에 할당하기 때문이다.

**"0번지가 특별하다" 는 내 설계 선택이다.** D 섹션에서 "리셋 중에 `instr_rom[0]` 이 계속
디코드된다" 고 쓴 것도, reset vector 를 0 으로 뒀기 때문에 생기는 결과다.

### F-4. 다음 확장 — ADDI 에 필요한 것 3가지

가장 적은 비용으로 I-type 을 열 수 있는 지점이다.

> **12/04 갱신 — S-type 작업이 이 중 둘을 대신 만들어줬다.** `imm_extends` 와 `mux_2x1`(`alusrc`)은
> 형식과 무관한 공용 부품이라 I-type 에서 그대로 쓴다. 대신 `alu_control` 을 4비트로 줄이면서
> **새 함정이 하나 생겼다**(아래 마지막 항목).

- [x] opcode `0010011` 디코드 추가 — **12/07 완료**
- [x] **sign extension** — **12/04 S-type 작업에서 `imm_extends` 로 만들어짐.** I-type case 만 추가하면 된다
- [x] ALU B 입력 **mux** — **12/04 S-type 작업에서 `mux_2x1` + `alusrc` 로 만들어짐.** 그대로 쓴다
- [x] `alu_control` 을 I-type 에서는 `{1'b0, funct3}` 로 — **12/07 확인.**
      control unit 에 이미 처리돼 있었고 `ADDI x5,x1,-1` 이 정상 동작한다 (I-4)

`addi x5, x0, -1` 이면 `imm = 1111_1111_1111` → 부호 확장 → `0xFFFFFFFF`.
**배운 점 1번(비트 패턴과 해석)이 폭 확장에서 다시 나오는 지점이다** — SRA 부호 확장 버그와 같은 원리다.

이것만 하면 ADDI 와 함께 NOP · `mv` · `li` 가 전부 따라온다.

---

## G. S-type 확장 + data_mem 자작 (2026-12-04)

같은 Vivado 프로젝트에서 이어서 작업했다. 수업에서 store 명령(S-type)과 데이터 메모리를
붙였고, `data_mem` 은 수업 전에 **혼자 두 번 짜봤다.**

> 이날의 컴퓨터 아키텍처 문답 전문: [`../docs/qa_20261204_arch.md`](../docs/qa_20261204_arch.md)

### G-1. 추가된 것

| 모듈 | 역할 |
|---|---|
| `rv32i_pkg` (패키지) | opcode / R-type / S-type 을 enum 으로. 파형에서 `ADD`, `SW` 로 보임 |
| `imm_extends` | 명령어에서 immediate 를 뽑아 32비트로 부호 확장 (지금은 S-type 만) |
| `mux_2x1` | ALU 의 B 입력을 `RD2` 냐 `imm_ext` 냐로 고름 (`alusrc`) |
| `data_mem` | 바이트 배열 64칸. `itype` 으로 SB/SH/SW 구분 |
| control unit | `alusrc`, `itype`, `dwe` 출력 추가 + S-type case |

**`alu_control` 이 10비트 → 4비트로 줄었다.** `{funct3, funct7}` 에서 `{funct7[5], funct3}` 로.
R-type 10개를 구분하는 데 `funct7` 은 `[5]` 한 비트만 있으면 된다 (`ADD`/`SUB`, `SRL`/`SRA`).

> **ISA 는 그대로이고 마이크로아키텍처만 바뀐 사례다.** 명령어 인코딩은 한 비트도 안 변했고,
> 내가 그것을 회로 안에서 어떻게 들고 다닐지만 바꿨다. (문답 Q1)

### G-2. `data_mem` — 저장 단위를 바이트로 고정한다

#### 수업판의 실제 동작 — SW 한 번이 4칸에 흩어진다

![SW 데이터 흐름](../docs/wave_sw_dataflow.png)

```
instr_rom[3] 01f09533   x10 = x1 << x31   = 1 << 31        = 0x80000000
instr_rom[4] 404555b3   x11 = x10 >>> x4  = SRA 4          = 0xF8000000
instr_rom[6] 00b1a4a3   sw x11, 9(x3)     daddr = 3 + 9    = 12
```

파형에서 `daddr = 12`, `dwdata = f8000000` 이 들어가고 네 칸이 이렇게 채워진다.

| 칸 | 값 | |
|---|---|---|
| `[12]` | `00` | ← **하위** 바이트 |
| `[13]` | `00` | |
| `[14]` | `00` | |
| `[15]` | `f8` | ← **상위** 바이트 |

**낮은 주소에 하위 바이트가 간다 — 리틀 엔디안이다.** 이 네 줄이 자작판이 재현하지 못한
동작이다. `daddr` 는 10진수, `dwdata` 는 16진수로 두면 "주소 12" 와 "f8 이 어느 칸" 이
동시에 읽힌다.

> 덤으로 `instr` 이 `00b1a4a3` 다음 `XXXXXXXX` 가 되는 것도 잡혔다.
> `instr_addr = 1c` → 인덱스 7, `instr_rom[7]` 미초기화.
> **`instruction_mem` 의 인덱스 범위 문제가 파형에 실제로 찍힌 것**이다.
>
> `rf_we` 가 S-type 구간에서 0 으로 떨어지는 것, `itype = SW`, `alu_control = ADD` 도 설계대로다.

### G-3. 어제 예측한 위험이 현실이 됐다

D 섹션에서 리셋 게이팅을 (c) 제어부로 정하며 이렇게 적었다 —
*"store 명령(S-type)과 데이터 메모리가 붙으면 똑같은 일이 메모리에서 일어난다.
register file 은 어차피 부팅 코드가 덮지만 **메모리는 복구할 수 없다**"*.

**하루 만에 `dwe` 가 생겼다.** 제어부는 여전히 `rst` 를 모른다.

지금 `instr_rom[0]` 이 R-type 이라 `dwe = 0` 이고, 그래서 **아직 메모리는 안 망가진다.**
그러나 그건 설계가 막은 게 아니라 **0번지에 우연히 R-type 이 있어서**다.
"시뮬에서 x 가 나와 괜찮아 보인다" 와 같은 종류의 우연이다.

- [ ] 리셋 게이팅을 `dwe` 가 더 늘기 전에 처리 (D-1)

---

## H. 리셋 타이밍 — 게이팅 선택의 두 번째 근거 (2026-12-05)

D-1 에서 리셋 게이팅을 (c) 제어부로 정한 근거는 **"막는 곳을 한 군데로 모은다"** 였다.
리셋 타이밍을 공부하고 나니 **다른 축에서도 같은 결론**이 나왔다.

### H-1. 리셋은 걸 때보다 **풀 때**가 까다롭다

| | 플립플롭이 하는 일 | 타이밍 규칙 |
|---|---|---|
| 리셋 **거는** 순간 | 무조건 0 으로 간다 — 결정이 하나뿐 | **없다** |
| 리셋 **푸는** 순간 | "리셋 모드" → "정상 모드" 로 **전환** | **있다** |

전환하는 그때 클럭 엣지가 오면, 플립플롭은 *"이번 엣지에 D 를 받나, 아직 0 을 유지하나"* 를
결정하지 못한다. 내부 피드백 루프가 중간 전압에서 흔들리다 임의의 값으로 떨어진다.

**D 가 안정적이어도 소용없다** — 흔드는 것은 D 가 아니라 **리셋 입력**이다.

이름은 D 입력의 setup/hold 에 대응한다.

| D 입력 | 비동기 리셋 입력 |
|---|---|
| setup time | **recovery time** — 해제가 클럭 엣지보다 최소 이만큼 앞서야 함 |
| hold time | **removal time** — 해제 후 최소 이만큼 유지돼야 함 |

실무에서는 **비동기 assert, 동기 deassert** 를 쓴다 (reset synchronizer). 리셋을 거는 건
클럭이 죽어 있어도 걸려야 하므로 비동기로, 푸는 건 플립플롭 두 개를 거쳐 클럭에 동기화해 내보낸다.

### H-2. 게이팅은 문제의 **종류**를 바꾼다

```
rst ──→ [control unit 조합 회로] ──→ rf_we ──→ register_file 의 FF enable
```

`rf_we` 는 플립플롭의 **enable**, 즉 **동기 입력**으로 들어간다. 경계는 "어느 핀이냐" 다.

| 들어가는 곳 | 규칙 |
|---|---|
| **비동기** set/reset 핀 | recovery / removal |
| **동기** 입력 (D, enable) | **setup / hold** |

**이게 유리한 이유 둘**

1. **STA 가 자동으로 본다.** setup/hold 는 모든 경로에서 검사하는 기본 항목이다.
   비동기 핀으로 가는 경로는 별도 제약을 걸어야 하고, 안 걸면 조용히 지나간다
2. **동기화 지점이 하나로 모인다** — 이쪽이 더 크다

```
rst ──→ [synchronizer] ──→ rst_sync ──→ [control unit] ──┬─→ rf_we
                                                          ├─→ dwe
                                                          └─→ pc_we (나중에)
```

`rst` 를 **한 번만** 동기화하면 제어부에서 나오는 **모든 쓰기 신호가 한꺼번에** 안전해진다.
저장소마다 비동기 리셋을 걸면 **저장소 개수만큼** recovery/removal 제약을 관리해야 한다.

> **다른 축인데 답이 같다.** "막는 곳을 한 군데로" 와 "동기화 지점을 한 군데로" 가
> 같은 모듈을 가리킨다.

단, 문제가 **사라지는 것은 아니다.** `rst` 가 클럭과 무관하게 바뀌는 한 조합 회로를 거쳐도
엣지 근처에서는 메타스테이블해질 수 있다. 게이팅이 바꾸는 것은 **문제의 종류와 관리 지점**이다.

### H-3. "992개 플립플롭" 은 비유가 아니었다

D-1 에서 `register_file` 에 리셋을 거는 비용으로 "992개 플립플롭" 을 들었는데, FPGA 에서는
**글자 그대로** 그렇게 된다.

```systemverilog
logic [31:0] register_file[1:31];
always_ff @(posedge clk) if (rf_we) register_file[WA] <= WD;
assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
```

쓰기 포트 하나 + 조합 읽기 → **distributed RAM(LUT RAM)으로 추론된다.**
그런데 **LUT RAM 에는 리셋 기능이 없다.** 리셋을 걸면 RAM 추론이 깨지고 진짜 플립플롭
992개 + 32:1 mux 들로 펼쳐진다. (Vivado 의 실제 추론 결과는 utilization 리포트로 확인 필요)

**ASIC 이라고 다르지 않다.** LUT 는 없지만 register file 매크로·SRAM 매크로에도 리셋이 없다.
SRAM 셀에 리셋 배선을 넣으려면 셀 구조를 바꿔야 해서 면적이 몇 배가 된다.

> **"대용량 저장소는 리셋하지 않는다" 는 FPGA 의 사정이 아니라 일반 원칙이다.**
> 대신 **유효성을 관리하는 신호**를 리셋한다 — 본인 FIFO 가 이미 그 구조다
> (`wptr`/`rptr`/`full`/`empty` 만 리셋, 데이터 배열은 안 함. `empty <= 1` 이 핵심).
> RV32I 에서 x0 을 `RA==0 ? 0 :` 로 처리한 것도 **저장소를 만드는 대신 읽기를 가로챈** 같은 계열이다.

### H-4. 시뮬레이션은 이 문제를 보여주지 않는다

시뮬레이터에는 "흔들림" 이라는 개념이 없다. 이벤트 순서를 정해 **항상 깔끔한 값**을 돌려준다.
**파형이 멀쩡해도 보드에서 깨질 수 있다.** 게이트 레벨 시뮬레이션이나 STA 로만 잡힌다.

#### 정정 — 이 TB 의 리셋 타이밍

G 섹션 작업 중 "지금 TB 는 해제가 posedge 와 겹친다" 고 적었던 것은 **틀렸다.**

```
posedge clk : 5, 15, 25, 35 ...
rst 걸림    : t=5    <- posedge 와 정확히 같은 시각
rst 풀림    : t=20   <- negedge. 다음 posedge 까지 5ns 여유
```

**해제는 안전하고, 오히려 거는 쪽이 posedge 와 겹친다.** 하드웨어에서 거는 것은 안전하지만
**시뮬레이션에서는 같은 시각의 두 이벤트라 순서가 보장되지 않는다.**
실제로 돌려보면 `t=25` 에 `pc_q = 4` 로 깔끔하게 나온다.

### 게이팅 작업 때 확인할 것

- [ ] 리셋 해제 직후 **명령 0 이 정확히 한 번** 실행되는지 — 건너뛰지도, 두 번도 아니게
- [x] 지금 TB 는 `rst` 를 t=5 에 **posedge 와 같은 시각**에 건다. 엣지에서 떨어뜨리면
      시뮬레이션 이벤트 순서 의존이 사라진다 — **12/10 수정. L-1 참고**

---

## I. I-type · IL-type 추가, VCS 로 환경 이동 (2026-12-07)

오전에 Vivado 로 I-type(연산)과 IL-type(로드)을 붙이고, 오후에 **MobaXterm 으로 원격 서버에
접속해 VCS + Verdi 로 옮겼다.** 거기서 Vivado 가 잡지 못한 에러가 하나 나왔다.
파형은 다시 Vivado 로 돌아와서 찍었다.

### I-1. 추가된 것

| | |
|---|---|
| `rv32i_pkg` | **별도 파일로 분리** (`rtl/pkg/rv32i_pkg.sv`). `OP_ITYPE`, `OP_ILTYPE`, `iltype_e` 추가 |
| `data_mem` | 읽기에 `LB`/`LH`/`LW`/`LBU`/`LHU` 5가지 case. **부호 확장은 LB·LH 만** |
| `control_unit` | `OP_ITYPE`, `OP_ILTYPE` 분기 + `wbsrc` 출력 추가 |
| `datapath` | `wbsrc` mux — `alu_result` 냐 `drdata` 냐 |
| `instr_rom` | `[0:15]` → `[0:31]`, 명령 22개 |
| `makefile` | VCS 컴파일 · `simv` 실행 · Verdi 기동. **패키지를 먼저 컴파일**하도록 파일 목록을 만든다 |
| `register_file.mem` | 레지스터 초깃값 31줄. **아직 `$readmemh` 로 읽는 곳이 없다** |

#### 패키지를 먼저 컴파일해야 한다

```makefile
generate_f:
	find -path $(PKGSRC) -name "*.sv" -print > pkg.f        # 패키지만 먼저
	cat pkg.f > files.f
	find $(SRC_ex) $(SRC_tb) -prune -path $(PKGSRC) -o -name "*.sv" -print >> files.f

comp: generate_f
	vcs $(VCS_OPT) -f files.f -o simv
```

`rv32i_pkg` 를 별도 파일로 뺐으므로 **컴파일 순서가 중요해졌다.** `files.f` 의 첫 줄이
패키지가 되도록 `pkg.f` 를 먼저 만들어 붙인다.

Vivado 는 Add Sources 로 추가하면 순서를 알아서 잡지만, **파일 하나만 추가하면
`rv32i_pkg` 를 못 찾는다는 에러가 난다.**

### I-2. VCS 에서만 난 에러 — `always_ff` 는 드라이버가 하나여야 한다

![VCS ICPD 에러](../docs/vcs_icpd_error.png)

```
Error-[ICPD] Illegal combination of drivers
  Variable "register_file" is driven by an invalid combination of procedural drivers.
  Variables written on left-hand of "always_ff" cannot be written to
  by any other processes, including other "always_ff" processes.

  The first driver is at "./tb/tb_rv32i.sv", 17:
      tb_rv32i.DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[i] = i;
  The second driver is at "./rtl/rv32i_datapath.sv", 89: always_ff @(posedge clk)
```

#### 원인

`always_ff` 는 `always` 와 달리 **"이 변수는 이 블록만 쓴다"** 를 컴파일러에게 약속하는 문법이다.
그런데 `register_file` 을 쓰는 곳이 셋이었다.

```
1. TB 의 계층 참조    DUT...U_REG_FILE.register_file[i] = i;
2. 모듈 안 initial    register_file[i] = i;
3. always_ff          register_file[WA] <= WD;
```

**`initial` 도 별개의 프로세스**라서 드라이버로 센다.

#### Vivado 에서는 왜 안 났나

**같은 코드가 Vivado xsim 에서는 통과했다.** 12/03~12/04 내내 TB 가 계층 참조로
`register_file` 을 초기화하고 있었는데 아무 말이 없었다.

> **도구마다 검사 강도가 다르다.** 12/02 에 같은 종류를 한 번 겪었다 —
> 중복 선언을 VCS 는 `Warning-[IPDW]` 로 넘기고 iverilog 는 에러로 막았다.
> 그때는 iverilog 가 엄격했고, 이번엔 VCS 가 엄격하다.
> **"한 시뮬레이터에서 통과" 는 코드가 맞다는 증거가 아니다.**

#### 수정 — 초기화를 `always_ff` 안으로

VCS 쪽은 초기화를 **같은 프로세스 안으로** 옮겨 드라이버를 하나로 만들었다.

```systemverilog
always_ff @(posedge clk) begin
    `ifdef VCS
        if (rst) begin
            for (int i=1; i<32; i++) register_file[i] <= i;
            register_file[17] <= -32'd1;
            register_file[16] <= 32'hff00aa55;
            register_file[15] <= 32'h80000001;
        end
        else
    `endif
    if (rf_we) begin
        if (WA != 0) register_file[WA] <= WD;
    end
end
```

Vivado 쪽은 모듈 레벨 `initial` 을 그대로 쓴다 (`` `ifdef VIVADO ``).

> **대가: 두 시뮬레이터의 초기화 경로가 다르다.**
> VCS 는 리셋으로, Vivado 는 `initial` 로 같은 값을 넣는다. 지금은 값이 같지만
> **한쪽만 고치면 조용히 어긋난다.** 그리고 VCS 분기는 D 섹션에서 "하지 말자" 고
> 결론 낸 **레지스터 파일 리셋** 그 자체다 — `` `ifdef VCS `` 안이라 합성에는 안 가지만,
> 시뮬레이션용 코드가 설계 의도와 반대 방향인 것은 기억해 둘 지점이다.

- [ ] `register_file.mem` + `$readmemh` 로 두 경로를 하나로 합치기
      — **명령어 ROM 쪽은 12/09 에 적용됐다** (K-2). 레지스터 쪽만 남았다

### I-3. 환경을 옮길 때 고친 것 3가지

| 문제 | 해결 |
|---|---|
| 컴파일은 되는데 파형이 안 나옴 — TB 에 클럭이 없었다 | `always #5 clk = ~clk;` 를 `` `ifdef VCS `` **밖으로** 꺼냈다 |
| xsim 이 `$fsdbDumpfile` / `$fsdbDumpvars` 에서 에러 | Verdi 전용이므로 `` `ifdef VCS `` **안에** 뒀다 |
| 패키지에 `` `define VCS `` 가 박혀 있어 Vivado 분기가 안 잡힘 | `rv32i_pkg.sv` 에서 `` `define VIVADO `` 로 바꿨다 |

### I-4. 검증 결과 — 22개 전부 명세와 일치

![I-type / IL-type 전체 파형](../docs/wave_itype_full.png)

RISC-V 명세대로 손으로 계산한 값과 RTL 실행 결과가 **전부 같다.**

| 레지스터 | 명령 | 결과 | |
|---|---|---|---|
| x18 | `LB  x18, 17(x3)` | `00000014` | 주소 20 |
| x19 | `LH  x19, 18(x3)` | `00001615` | `mem[21],[22]` = 0x15, 0x16 |
| x20 | `LW  x20, 19(x3)` | `19181716` | `mem[22..25]` 리틀엔디안 |
| x21 | `LBU x21, 20(x3)` | `00000017` | 부호 확장 없음 |
| x22 | `LHU x22, 21(x3)` | `00001918` | |
| x23 | `ADDI x23, x3, 22` | `00000019` | |
| x24 | `SLTI  x24, x17, 0` | `00000001` | x17 = −1, **signed** 비교 |
| x25 | `SLTIU x25, x17, 0` | `00000000` | 같은 값, **unsigned** 비교 |
| x26 | `XORI x26, x16, -1` | `00ff55aa` | 비트 반전 |
| x27 | `ORI  x27, x16, -1` | `ffffffff` | |
| x28 | `ANDI x28, x16, -1` | `ff00aa55` | 그대로 |
| x29 | `SLLI x29, x15, 5` | `00000020` | |
| x30 | `SRLI x30, x15, 5` | `04000000` | 0 채움 |
| x31 | `SRAI x31, x15, 5` | `fc000000` | **부호 채움** |

**x24/x25 와 x30/x31 이 쌍으로 들어간 게 핵심이다.** 같은 입력에 signed 와 unsigned,
논리 시프트와 산술 시프트를 나란히 넣어서 **12/03 에 잡았던 ALU 버그 3건이 돌아오지 않았는지**
한 화면에서 확인된다.

#### 처음엔 x30 과 x31 이 같았다

```
instr_rom[20] = 0x0057DF13     SRLI
instr_rom[21] = 0x0057DF93     SRLI   <- SRAI 로 쓰려던 것
```

I-type 에서 **SRAI 는 `imm[11:5] = 0100000`** 이어야 한다. `0x4057DF93` 으로 고쳐
`fc000000` 이 나왔다. **인코딩 실수였고 RTL 은 정상이었다.**

#### 12/03 에 적어둔 함정은 이미 막혀 있었다

F-4 에서 *"`alu_control` 을 `{funct7[5], funct3}` 로 줄이면 I-type 에서 `instr[30]` 이
imm 비트라 `ADDI x5,x0,-1` 이 SUB 로 해석된다"* 고 적었는데, control unit 에 이미 처리돼 있었다.

```systemverilog
OP_ITYPE: begin
    if (funct3 != 3'b101) alu_control = {1'b0, funct3};       // 상위 비트 0 고정
    else                  alu_control = {funct7[5], funct3};  // SRLI/SRAI 만 instr[30] 사용
end
```

`ADDI x5, x1, -1` → `0x00000000` 로 정상 동작을 확인했다.

### I-5. 메모리 파형

![data_memory](../docs/wave_data_memory.png)

`SW` 가 쓴 `[12]~[15]` 만 바뀐다 (`0c,0d,0e,0f` → `00,00,00,f8`).
`x11 = 0xf8000000` 이 리틀엔디안으로 분해된 결과다. 로드가 읽는 `[16]~[25]` 는 변하지 않는다.

### I-6. 남은 것

- [ ] `data_mem` 의 빈 인스턴스 정리 — `data_sram U_DATA_SRAM (.clk(), .dwe(), ...)` 가
      모든 포트 미연결로 들어가 있다. 합성 시 경고
- [ ] `drdata` 의 LW case 가 `data_memory[daddr+3]` 까지 읽는데 배열은 `[0:63]`.
      `daddr ≥ 61` 이면 범위 밖
- [ ] 기대값 자동 판정 — 지금은 22개를 눈으로 대조한다. 명령이 늘면 불가능하다

---

## J. B-type · U-type 추가, J-type 작업 중 (2026-12-08)

분기(B-type)와 상위 immediate(U-type)를 붙여 시뮬레이션까지 돌렸고,
점프(J-type)는 **작업 중에 수업이 끝났다.**

### J-1. 추가된 것

| 형식 | opcode | 명령 | 상태 |
|---|---|---|---|
| B-type | `110_0011` | BEQ BNE BLT BGE BLTU BGEU | **시뮬레이션 완료** (BEQ · BNE) |
| U-type (LUI) | `011_0111` | LUI | 구현 |
| U-type (AUIPC) | `001_0111` | AUIPC | 구현 |
| J-type (JAL) | `110_1111` | JAL | **작업 중** |
| J-type (JALR) | `110_0111` | JALR | **작업 중** |

`rv32i_pkg` 에 `btype_e` enum 과 opcode 5개가 추가됐다.

#### 데이터패스가 커진 지점 세 군데

**1. PC 경로에 덧셈기와 mux 가 늘었다**

```
            ┌─ pc_jalr ─┐
pc ─────────┤  (jalr)   ├─→ pc_alu ─→ pc_imm ─┐
rd1 ────────┘                                  ├─ mux ─→ pc_next
pc ──→ pc_alu(+4) ─→ pc_4 ─────────────────────┘
                        sel = (b_taken & branch) | jal
```

**메인 ALU 는 같은 클럭에 비교에 쓰이므로 `pc_alu` 를 따로 둔다** — 12/03 설계 판단 3번
("PC 는 전용 가산기를 쓴다")이 분기에서 확장된 모습이다.

**2. `b_taken` — datapath 에서 control 로 올라가는 첫 신호**

ALU 가 비교 결과를 내고 제어부가 그걸로 PC 를 고른다.
지금까지 제어 신호는 **control → datapath 한 방향**이었는데, 여기서 처음 역방향이 생겼다.

**3. 쓰기 소스가 2개 → 5개**

`mux_wb` 로 바뀌면서 `wbsrc` 가 1비트에서 3비트가 됐다.

| `wbsrc` | 값 | 쓰는 명령 |
|---|---|---|
| `000` | `alu_result` | R · I · S |
| `001` | `drdata` | IL (로드) |
| `010` | `imm_ext` | LUI |
| `011` | `pc_imm` | AUIPC |
| `100` | `pc_4` | JAL · JALR |

**AUIPC 와 JAL 이 같은 `pc_alu` 결과를 쓰지만 목적이 다르다** — AUIPC 는 `pc+imm` 을
레지스터에 쓰고, JAL 은 그 값을 PC 로 보내면서 `pc+4` 를 레지스터에 쓴다.

### J-2. B-type 시뮬레이션

![B-type BEQ / BNE 파형](../docs/wave_btype_beq_bne.png)

```systemverilog
instr_rom[10] = 32'hfe320ce3;   // if (x4 == x3) pc += -8
instr_rom[11] = 32'hfe321ae3;   // if (x4 != x3) pc += -12
```

**둘 다 음수 offset 으로 넣어 뒤로 분기**시켰다. B-type immediate 는 비트가 흩어져 있고
최하위 비트가 항상 0 이라, 부호 확장과 재조립이 맞는지 보는 자리다.

```systemverilog
OP_BTYPE: imm_ext = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
```

### J-3. J-type — 작업 중인 지점

수업이 끝난 시점의 상태다. **아직 컴파일되지 않는다.**

| 위치 | 상태 |
|---|---|
| `imm_extends` 의 `OP_JTYPE` | `OP_JTYPE ; begin` — 콜론이 아니라 세미콜론 |
| `program_counter` 의 `U_PC_JAL_MUX` | `.sel (jalr)` 뒤에 쉼표 없음 |

J-type immediate 에 본인이 남긴 주석:

```systemverilog
imm_ext = {{12{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
//        i think instr[31] is needed but he doesnt
```

> **확인할 것:** J-type offset 은 21비트(`imm[20:1]`, 최하위 0)다.
> 부호 확장이 12비트면 12+1+8+1+10+1 = 33비트가 된다. 11비트여야 32비트다.
> 수업 판과 다른 이유를 비트 수로 확인해볼 것.

- [x] `OP_JTYPE ;` → `:` 수정 — **12/09 완료** (K-1)
- [x] `U_PC_JAL_MUX` 의 `.sel` 뒤 쉼표 — **12/09 완료** (K-1)
- [x] J-type imm 폭 재확인 — **12/09 완료**, 33 → 32비트 (K-1)
- [x] JAL / JALR 시뮬레이션 파형 — **12/09 완료** (K-4)

### J-4. 한글 주석이 소실됐다

원격 서버를 오가면서 **파일이 UTF-8 → ASCII 로 바뀌어 한글 주석이 공백이 됐다.**

```
어제 (레포)   logic [31:0] instr_rom[0:31];  //테스트에 용이, 데이터 저장에 용이 ...
오늘          logic [31:0] instr_rom[0:15];  //
```

`instruction_mem.sv` 2줄, `rv32i_datapath.sv` 2줄. `data_mem.sv` 만 UTF-8 로 남았다.

> 코드는 멀쩡하고 **주석만 사라져서 눈치채기 어렵다.**
> 영문 주석으로 쓰거나, 편집기 인코딩을 UTF-8 로 고정해야 한다.

- [ ] 소실된 주석 복구 (어제 커밋에서 가져올 수 있음)

### J-5. 다른 변화

- `instr_rom` 이 `[0:31]` → `[0:15]` 로, 명령 22개 → 12개로 줄었다.
  **12/03~12/07 의 I/IL-type 검증 시나리오가 빠졌다** — 어제 "쌍으로 배치해 회귀를 확인한다"
  고 적은 그 자극이다
- `` `define VIVADO `` → `` `define VCS `` (원격 서버 작업)

---

## K. J-type 완성, 컴파일러 출력 실행 (2026-12-09)

JAL / JALR 을 마무리하고, **RISC-V 컴파일러가 뽑은 실제 함수를 그대로 실행**했다.
명령어를 손으로 인코딩하던 단계에서 벗어난 날이다.

### K-1. 어제 남긴 문제 3건이 전부 해결됐다

| | 어제 | 오늘 |
|---|---|---|
| `imm_extends` 의 `OP_JTYPE` | `OP_JTYPE ; begin` | `OP_JTYPE : begin` |
| `U_PC_JAL_MUX` | `.sel (jalr)` 뒤 쉼표 없음 | `.sel (jalr),` |
| J-type imm 폭 | **33비트** | **32비트** |

```systemverilog
// 어제 — instr[31] 이 두 번 들어가 33비트
imm_ext = {{12{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

// 오늘 — 12 + 8 + 1 + 10 + 1 = 32
imm_ext = {{12{instr[31]}},             instr[19:12], instr[20], instr[30:21], 1'b0};
```

### K-2. 명령어 ROM 을 `$readmemh` 로 바꿨다

```systemverilog
initial begin
    `ifdef SIM_DEBUG
        instr_rom[0] = 32'h006283b3;    // 손으로 인코딩한 명령들
        ...
    `endif
    `ifdef SIM_ROM
        $readmemh("./rtl/rv32i_instr.rom", instr_rom);
    `endif
end
```

**매크로로 두 경로를 전환한다.** `SIM_DEBUG` 는 수업에서 만든 수동 시나리오,
`SIM_ROM` 은 컴파일러 출력이다. 지금은 `SIM_DEBUG` 를 주석 처리하고 `SIM_ROM` 으로 돈다.

`instr_rom` 도 `[0:15]` → `[0:63]` 으로 늘렸다 — 컴파일 결과가 19개 명령이고
스택을 쓰므로 여유가 필요하다.

> 이 방식의 이득은 **RTL 을 고치지 않고 프로그램만 바꿀 수 있다**는 것이다.
> 12/04 와 12/08 에 두 번, 시나리오를 바꾸면서 이전 자극이 주석 처리돼 사라졌는데
> **`.rom` 파일을 바꿔 끼우면 그 문제가 없다.**

새 매크로 `SIGNAL_DEBUG` 도 생겼다 — control unit 의 enum 디버그 신호
(`opcode_dbg`, `rtype_dbg` …)만 따로 켜고 끈다. `SIM_DEBUG` 와 분리해서
**"자극" 과 "파형 관측" 을 따로 제어**할 수 있게 됐다.

### K-3. 컴파일러 출력 — C 함수가 그대로 돈다

`rv32i_instr.rom` 19줄을 디스어셈블한 결과다.

빌드는 <https://godbolt.org/> 의 **RISC-V (32-bits) gcc 16.2.0**, **`-O0`** 로 했다.

```
  주소   기계어      어셈블리                        역할
    0  10000113  addi sp, zero, 256          ★ 손으로 추가 — 스택 포인터 초기화
    4  fe010113  addi sp, sp, -32          ┐
    8  00112e23  sw   ra, 28(sp)           │  함수 프롤로그
   12  00812c23  sw   s0, 24(sp)           │  복귀 주소와 프레임 포인터 저장
   16  02010413  addi s0, sp, 32           ┘
   20  fe042623  sw   zero, -20(s0)            i = 0
   24  0100006f  jal  zero, 16                 조건 검사로 점프 (-> 40)
   28  fec42783  lw   a5, -20(s0)          ┐
   32  00178793  addi a5, a5, 1            │  루프 본문 : i++
   36  fef42623  sw   a5, -20(s0)          ┘
   40  fec42703  lw   a4, -20(s0)          ┐
   44  00900793  addi a5, zero, 9          │  조건 : 9 >= i 이면 반복
   48  fee7d6e3  bge  a5, a4, -20          ┘  (-> 28)
   52  00000013  addi zero, zero, 0            NOP
   56  00000013  addi zero, zero, 0            NOP
   60  01c12083  lw   ra, 28(sp)           ┐
   64  01812403  lw   s0, 24(sp)           │  함수 에필로그
   68  02010113  addi sp, sp, 32           ┘
   72  00008067  jalr zero, 0(ra)              ret
```

원본 C 는 [`../sw/ex2_while.c`](../sw/ex2_while.c), 컴파일러가 낸 어셈블리는
[`../sw/ex2_while.s`](../sw/ex2_while.s) 다. 세 예제의 C · 어셈블리 · 기계어가
모두 [`../sw/`](../sw/) 에 있다.

```c
void main(void) {
    int a = 0;
    while (a < 10) {
        a = a + 1;
    }
}
```

#### 스택 포인터는 컴파일러가 안 준다

컴파일러 출력은 `addi sp, sp, -32` 부터다. **`sp` 에 처음 값을 넣는 명령이 없다** —
보통 부팅 코드(crt0)나 링커 스크립트가 해주는 일이기 때문이다.
이 CPU 에는 OS 도 부트로더도 없으므로 `addi sp, zero, 256` 을 맨 앞에 직접 넣었다.

> 이것이 없으면 `sp` 가 `x` 인 채로 `addi sp, sp, -32` 가 돌고,
> 그 뒤 모든 `sw`/`lw` 주소가 `x` 가 된다.

#### 여기서 처음 돌아간 것들

| | |
|---|---|
| **스택** | `sp` 를 내리고 `ra`·`s0` 를 저장했다가 되돌린다. 메모리 쓰기/읽기가 실제 용도로 쓰인다 |
| **함수 호출 규약** | `ra`(x1) 가 복귀 주소, `s0`(x8) 가 프레임 포인터, `a4`/`a5`(x14/x15) 가 임시값 |
| **`jal zero, 16`** | rd 가 `zero` 라 **복귀 주소를 버린다** — 단순 점프(`j`)의 실체 |
| **`jalr zero, 0(ra)`** | **`ret` 의 실체.** `ra` 로 돌아가면서 복귀 주소는 버린다 |
| **루프** | 조건 검사가 **뒤에** 있고 처음에 점프로 건너뛴다 — 컴파일러가 만든 `for` 의 전형적 배치 |

> **`jal` 과 `jalr` 의 rd 가 `zero` 인 것이 핵심이다.**
> 12/03 에 x0 를 `RA==0 ? 0 :` 로 처리하고 쓰기를 버리게 만든 것이,
> 여기서 **`j` 와 `ret` 이라는 실제 기능**으로 돌아왔다.
> 전용 명령을 만들지 않고 x0 로 해결하는 것이 RV32I 가 작은 ISA 를 유지하는 방식이다.

### K-4. 파형

> 모든 신호를 켜고 찍은 원본에서 **중복된 스코프를 잘라냈다.**
> `register_file[2]~[31]` 30행, `Register_file` 스코프가 `Data_path`·`G3`/`G5` 와
> 겹치는 부분이 그 대상이다.

#### JAL — 손으로 인코딩한 시나리오

![JAL 파형 1](../docs/wave_jal_1.png)

`pc = 40` 에서 `instr = 80 00ef` (`jal x1, 8`) 가 실행된다.
`register_file[1]`(ra) 이 **44 = pc + 4** 로 바뀌는 것이 보인다 — 복귀 주소 저장이다.
`imm_ext` 가 8 이고 다음 `pc` 가 48 이 된다.

![JAL 파형 2](../docs/wave_jal_2.png)

같은 구간을 디코드 신호 중심으로 본 것. `opcode_dbg` 가 `OP_JTYPE` 으로 바뀌는 지점과
`b_taken`·`branch` 가 분기 명령에서만 뜨는 것을 대조할 수 있다.

#### 컴파일러 출력 — `while` 루프

C 코드:

```c
void main(void) {
    int a = 0;
    while (a < 10) {
        a = a + 1;
    }
}
```

![컴파일 결과 1](../docs/wave_compiled_1.png)
![컴파일 결과 2](../docs/wave_compiled_2.png)

![컴파일 결과 3](../docs/wave_compiled_3.png)

**`pc` 행에 루프가 그대로 보인다** — `28 → 32 → 36 → 40 → 44 → 48` 이 반복되고,
`b_taken` 이 매 주기 한 번씩 뜬다. 10회 돈 뒤 `48` 에서 분기가 거짓이 되어
`52 → 56 → 60 → 64 → 68 → 72` 로 빠져나가 에필로그와 `ret` 으로 간다.

`jal` 은 맨 앞에서 한 번(조건 검사로 점프), `jalr` 은 맨 끝에서 한 번(`ret`) 뜬다.

![컴파일 결과 4](../docs/wave_compiled_4.png)

TB 실행 시간을 `#200` → `#1000` 으로 늘렸다. 루프가 10회 도므로 사이클이 훨씬 많이 필요하다.

#### 어셈블리와 기계어의 이름이 다르다

`.s` 에는 RV32I 에 **없는 명령**이 여럿 적혀 있다. 어셈블러가 치환하는 pseudo-instruction 이다.

| `.s` | 실제 기계어 |
|---|---|
| `j .L2` | `jal zero, offset` |
| `li a5, 9` | `addi a5, zero, 9` |
| **`ble a4, a5, .L3`** | **`bge a5, a4, offset`** — 피연산자를 뒤집는다 |
| `mv a0, a5` | `addi a0, a5, 0` |
| `call adder` | `jal ra, offset` |
| `jr ra` | `jalr zero, 0(ra)` |

**`ble` 가 특히 그렇다.** RV32I 분기 명령은 6개뿐이고 `ble` 는 없다.
`a4 <= a5` 와 `a5 >= a4` 가 같은 뜻이라 **순서만 바꿔 `bge` 로** 만든다.

> 명령을 늘리지 않고 어셈블러가 이름만 바꾸는 것 —
> x0 로 `j`·`ret`·`nop` 을 만드는 것과 같은 계열이다.

### K-5. 남은 것

- [ ] [`../sw/ex3_call.c`](../sw/ex3_call.c) 를 돌려 **중첩된 `jal`/`ret`** 확인 —
      함수 안에서 함수를 부르면 `ra` 를 저장해야 하는 이유가 파형에 드러난다

---

## L. 리셋 타이밍 수정 + `LH` 부호 확장 버그 (2026-12-10)

12/07 에 붙인 `IL-type` 로드 5종 중 **부호 확장 2종이 서로 어긋나 있었다.**
파형으로는 4일 동안 안 보였다.

### L-1. TB 리셋을 클럭 엣지에서 떼어냈다 (H-5 해결)

```systemverilog
// 수정 전                    // 수정 후
rst=1;                        #5;
#10;                          rst=1;
rst=0;   // t=10, posedge     #15;
                              rst=0;   // t=20, negedge
```

`always #5 clk = ~clk` 이면 posedge 는 t=10, 20, 30 … 이다.
수정 전은 **리셋 인가(t=5)** 가 아니라 **해제(t=10)** 가 posedge 와 겹쳤다.
시뮬레이터가 같은 시각의 두 이벤트를 어느 순서로 처리하느냐에 결과가 달렸다는 뜻이다.

수정 후 해제는 t=20 **negedge** — 다음 posedge 까지 5ns. H 섹션의 **recovery time**
개념을 TB 에 그대로 적용한 것이다. 실제 칩이라면 이 5ns 가 recovery 마진이 된다.

### L-2. `LH` 가 부호비트를 틀린 바이트에서 뽑았다

```systemverilog
// 수정 전 — 3'b000(LB)·3'b001(LH) 에 부호 확장이 없고, 3'b100(LBU)·3'b101(LHU) 에 들어가 있었다
3'b001: drdata = {{16{1'b0}}, data_memory[daddr+1], data_memory[daddr]};              // LH  = LHU
3'b101: drdata = {{16{data_memory[daddr][7]}}, data_memory[daddr+1], ...};            // LHU = 부호 확장
```

부호 확장 대상이 **정반대로 들어가 있었다.** 그걸 맞바꾼 뒤에도 `LH` 가 하나 남았다 —
**부호비트를 낮은 바이트에서 뽑고 있었다.**

```systemverilog
{{16{data_memory[daddr][7]}}, data_memory[daddr+1], data_memory[daddr]}
//     ^^^^^^^^^^^^^^^^^^^^ 낮은 바이트의 bit7
```

리틀엔디안이면 하프워드는 `{[daddr+1], [daddr]}` 이고, **bit15 는 `[daddr+1][7]`** 이다.
`[daddr][7]` 은 bit7 — 하프워드 중간에 있는 비트다.

#### 왜 파형으로 안 보였나

**두 바이트의 MSB 가 같으면 우연히 맞는 값이 나온다.**
TB 에서 쓰던 `0x1918`, `0x0017` 같은 값은 양쪽 bit7 이 모두 0 이라 결과가 같았다.

드러나는 조건은 **두 바이트의 MSB 가 다를 때**다.

| 메모리 (리틀엔디안) | 하프워드 | 수정 전 `LH` | 명세 |
|---|---|---|---|
| `[16]=FF, [17]=7F` | `0x7FFF` (양수) | `ffff7fff` | `00007fff` |
| `[32]=00, [33]=80` | `0x8000` (음수) | `00008000` | `ffff8000` |

**부호가 정반대로 나온다.** `0x7FFF` 는 32767 인데 -32769 가 되고,
`0x8000` 은 -32768 인데 32768 이 된다.

> 경곗값 고르기(A 섹션)와 같은 교훈이다 — **두 바이트가 다른 값을 가져야**
> 어느 바이트를 봤는지 구분된다. 같은 값으로는 버그가 숨는다.

### L-3. `data_sram` 빈 인스턴스 제거

`data_mem` 안에 포트가 전부 비어 있는 `data_sram U_DATA_SRAM` 인스턴스와,
본문이 비어 있는 `data_sram` 모듈 정의가 남아 있었다. **SRAM 매크로로 바꿀 자리를
표시해둔 흔적**이었는데, 연결이 없어 합성에서 떠 있는 블록이 된다. 지웠다.

### L-4. 남은 것

- [ ] `DEPTH` 파라미터가 선언만 되어 있고 `data_memory[0:255]` 는 하드코딩 —
      진도 나가면서 채운다
- [ ] `LW` 가 `daddr+3` 까지 읽는데 배열이 `[0:255]` 다. `daddr = 253` 이면 범위 밖
- [ ] 두 바이트 MSB 가 다른 값으로 `LH` 회귀 테스트 명령을 `instr_rom` 에 추가

---

## E. 보강 시나리오 — 짤 때 볼 것


아직 안 돌렸다. 아래는 **무엇을 확인할 시나리오인지**만 적어둔 것이고,
명령어 인코딩과 기댓값은 직접 정한 뒤 결과를 여기에 채운다.

| 확인하려는 것 | 왜 |
|---|---|
| `x0` 를 rd 로 쓰기 | 버려져야 한다. ADD/SLL 등 아무 R-type 으로 가능 |
| `rs1 == rs2 == rd` | 같은 레지스터를 읽고 쓰는 경우. 조합 읽기 → 동기 쓰기 순서가 맞나 |
| 시프트량 0 | `in2[4:0]` 이 0 일 때 값이 그대로 나오나 |
| 시프트량 32 이상 | `[4:0]` 으로 잘려 **32 → 0**, **33 → 1** 이 되는지 |
| 같은 값끼리 `SLT` / `SLTU` | `<` 이므로 같으면 0 |

**짤 때 주의할 점이 하나 있다 — 순차 실행이라 시나리오끼리 간섭한다.**
`rs == rd` 테스트는 **그 레지스터의 값을 바꾼다.** 그 레지스터를 뒤 시나리오의 소스로도
쓰고 있으면 뒤 결과가 전부 어긋난다. **"앞 명령이 뒤 명령의 입력을 건드리지 않는지"**
를 시나리오 표에 같이 적어두면 좋다.

시프트량 33 을 만들려면 `32'd33` 이 든 레지스터가 필요하다. 현재 TB 초기화에서
x8~x22 는 destination 으로 쓰이므로 **x23 이후가 비어 있다.**

#### 지금 코드에서 미리 보이는 것 (코드 읽어서 나온 지적)

`x0` 에 쓰기가 막히는 경로가 **읽기와 쓰기에서 다르다.**

```systemverilog
logic [31:0] register_file[1:31];                       // 0번 칸이 아예 없다
always_ff @(posedge clk) if (rf_we) register_file[WA] <= WD;   // WA=0 -> 범위 밖
assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];          // 읽기는 mux 가 0 강제
```

읽기는 **의도한 설계**지만, 쓰기는 배열 선언이 `[1:31]` 이라 **범위 밖이 되어 버려지는
것**이다. 시뮬레이션은 범위 밖 쓰기를 무시하지만, **합성에서 WA 디코더가 0 번을 고를 때
어디에 쓰는지는 별도 확인이 필요하다.**

### 남은 것

- [ ] 리셋 중 `rf_we` 게이팅 (제어부) — D-1
- [ ] 보강 시나리오 직접 작성 → 시뮬레이션 → 결과를 E 섹션에 채우기

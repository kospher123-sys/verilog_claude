# 20261203_rv32i — RV32I 단일 사이클 CPU (설계 과정 기록)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-03 ~ 12-09 |
| 언어 | SystemVerilog |
| 출처 | 수업 + 자작 검증 시나리오 |
| 상태 | 2026-12-09 까지의 작업 로그. 검증 완료본은 [`showcase/rv32i_cpu`](../showcase/rv32i_cpu/) |
| 시뮬레이터 | Vivado xsim → VCS / Verdi (12/07 이후) |

> 이 폴더는 **설계 과정 기록**입니다. `rtl/` 은 12/09 시점 코드라
> `BLT`/`BLTU` 비교(`<=` → `<`)와 `jalr` 목적지 마스킹(`pc_imm & ~1`)이 **수정 전** 상태입니다.
> 두 건 모두 이후 명령어 검증 과정에서 찾아 고쳤고, 완료된 RTL 은
> [`showcase/rv32i_cpu`](../showcase/rv32i_cpu/) 에 있습니다 —
> `jalr` 건은 그 README 의 "찾은 버그" 절에 재현 과정까지 적어뒀습니다.

## 설계 개요

`20261202_dedicated_cpu1` 의 전용 하드웨어에서 **명령어를 해석하는 CPU** 로 넘어가는 단계입니다.
전용 CPU 는 FSM 이 할 일을 state 로 고정해 뒀지만, 여기서는 **명령어 비트가 제어 신호를 결정**합니다.

```
rv32i_top
├── instruction_mem          instr_rom[0:15], 주소 하위 2비트를 버려 word 단위 접근
└── rv32i_cpu
    ├── rv32i_control_unit   opcode/funct3/funct7 -> rf_we, alu_control
    └── rv32i_datapath
        ├── register_file    x1~x31 (x0 는 저장소 없이 상수 0), 동기 쓰기 / 조합 읽기
        ├── alu              alu_control 10비트 = {funct3, funct7} 로 10개 연산 선택
        └── program_counter
            ├── pc_alu       pc + 4
            └── register_pc  비동기 리셋, 리셋 시 0
```

### 한 사이클 동작 — ADD

![ADD 데이터 흐름](docs/wave_add_dataflow.png)

위에서 아래로 그대로 데이터 흐름이다.

```
instr 00128433
  → opcode 0110011 (R-type) · funct3 000 · funct7 0000000
  → alu_control 0000000000
  → RA1=5, RA2=1   →   RD1=-1, RD2=1
  → alu_result = 0
  → WA=8, WD=0     →   x8 : 00000008 → 00000000
  → pc=0, pc_next=4
```

`alu_control` 을 2진수로 보면 **`{funct3, funct7}` 이 그대로 이어붙은 것**이 보인다.

| 명령 | funct3 | funct7 | alu_control |
|---|---|---|---|
| ADD | `000` | `0000000` | `000` `0000000` |
| SUB | `000` | `0100000` | `000` `0100000` |
| SLL | `001` | `0000000` | `001` `0000000` |

`alu_result = 0` 인 것은 `-1 + 1` 이기 때문이다. Hex 로 보면 `00000000` 이라 이유가 안 보이는데,
**Signed Decimal 로 바꾸면 오버플로 wrap 이 그대로 읽힌다.**

**핵심 설계 판단 3가지**

1. **`alu_control = {funct3, funct7}` (10비트)** — 디코더를 따로 두지 않고 명령어 필드를 그대로 ALU 에 전달한다.
   R-type 만 있는 동안은 이것으로 10개 연산이 전부 구분된다 (`SRL`/`SRA`, `ADD`/`SUB` 가 funct7 으로 갈린다)
2. **`x0` 는 저장소를 만들지 않는다** — `register_file[1:31]` 로 선언하고 읽기에서 `(RA == 0) ? 32'd0 : ...`.
   `20261202_dedicated_cpu1` 의 register file 에서 쓴 것과 같은 방식
3. **PC 는 전용 가산기(`pc_alu`)를 쓴다** — ALU 와 공유하지 않는다. 분기 명령이 들어오면 달라질 부분
5. **데이터 메모리의 저장 단위는 바이트 하나로 고정한다** — `logic [7:0] data_memory[0:63]`.
   SB/SH/SW 는 "몇 칸을 건드리냐" 만 다르다. 크기별로 배열을 나누면 같은 주소가 명령어마다
   다른 곳을 가리킨다 ([`versions/CHANGELOG.md`](versions/CHANGELOG.md) G-2)
4. **instruction memory 를 조합 읽기로 둔다** — 단일 사이클은 한 클럭 안에 fetch→decode→execute→writeback
   을 전부 끝내는 것이 전제다. BRAM 은 **동기 읽기(1클럭 지연)** 라 fetch 에 한 클럭이 추가되어 그 전제가
   깨진다. 그래서 작은 LUT ROM 을 쓴다 — **크기 선택이 아니라 타이밍 제약에서 나온 결정**이다

## 지원하는 연산 — R-type 10개

| 연산 | funct3 | funct7 | | 연산 | funct3 | funct7 |
|---|---|---|---|---|---|---|
| ADD | 000 | 0000000 | | SRL | 101 | 0000000 |
| SUB | 000 | 0100000 | | SRA | 101 | 0100000 |
| XOR | 100 | 0000000 | | SLT | 010 | 0000000 |
| OR | 110 | 0000000 | | SLTU | 011 | 0000000 |
| AND | 111 | 0000000 | | SLL | 001 | 0000000 |

## 컴파일러 출력을 실행한다

RISC-V 컴파일러가 뽑은 함수를 `$readmemh` 로 읽어 그대로 돌린다.
스택 프레임, 함수 프롤로그/에필로그, 루프, `ret` 이 전부 동작한다.

```c
for (int i = 0; i <= 9; i++) { }
```

C 소스는 [`sw/`](sw/) 에 있다. 자세한 디스어셈블과 파형은
[`versions/CHANGELOG.md`](versions/CHANGELOG.md) K-3

## 지원하는 명령

| 형식 | 개수 | 명령 |
|---|---|---|
| R-type | 10 | ADD SUB SLL SLT SLTU XOR SRL SRA OR AND |
| I-type | 9 | ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI |
| IL-type | 5 | LB LH LW LBU LHU |
| S-type | 3 | SB SH SW |
| B-type | 6 | BEQ BNE BLT BGE BLTU BGEU |
| U-type | 2 | LUI AUIPC |
| J-type | 2 | JAL JALR |

`SUBI` 는 RV32I 에 없다 — `ADDI` 에 음수 immediate 를 쓴다.

## 메모리 명령 — S-type 3개

| 명령 | funct3 | 쓰는 바이트 수 |
|---|---|---|
| SB | 000 | 1 |
| SH | 001 | 2 |
| SW | 010 | 4 |

주소는 **바이트 단위**다. `instruction_mem` 은 워드 배열이라 `instr_addr[31:2]` 로 나누지만,
`data_mem` 은 **바이트 배열이라 `daddr` 를 그대로 인덱스로 쓴다.** 둘의 처리가 다른 이유는
명령어가 항상 4의 배수에 정렬되는 반면 데이터는 그렇지 않기 때문이다.

## 파일

### RTL
- `rtl/rv32i.sv` — top (`rv32i_top`)
- `rtl/rv32i_cpu.sv` — 제어부 + 데이터패스 결합, **`rv32i_pkg` 패키지**(opcode/R-type/S-type enum)
- `rtl/rv32i_control_unit.sv` — opcode 디코드 → `rf_we` · `alusrc` · `alu_control` · `itype` · `dwe`
- `rtl/rv32i_datapath.sv` — register file, ALU, `imm_extends`, `mux_2x1`, PC
- `rtl/instruction_mem.sv` — 명령어 ROM (워드 배열)
- `rtl/data_mem.sv` — 데이터 메모리 (**바이트 배열**), 로드 5종의 폭·부호 확장
- `rtl/rv32i_pkg.sv` — opcode / R · S · IL-type enum (12/07 에 별도 파일로 분리)

### Testbench
- `tb/tb_rv32i.sv`

### 빌드
- `makefile` — VCS 컴파일 · `simv` 실행 · Verdi 기동 (원격 서버용).
  `rv32i_pkg.sv` 를 먼저 컴파일하도록 파일 목록을 만든다
- `rtl/register_file.mem` — 레지스터 초깃값 (아직 미사용)

## 검증 결과

경곗값을 포함한 R-type 15개 명령 시나리오를 작성해 전부 명세와 대조했습니다.

![ALU 검증 결과](docs/wave_alu_results.png)

| reg | 연산 | 결과 | reg | 연산 | 결과 |
|---|---|---|---|---|---|
| x8 | ADD `0xFFFFFFFF + 1` | `00000000` | x16 | SRL `>>32` | `ffffffff` |
| x9 | SUB `0xFFFFFFFF - 1` | `fffffffe` | x17 | SRL `>>31` | `00000001` |
| x10 | SLL `<<1` | `fffffffe` | x18 | SRA `>>>1` | `ffffffff` |
| x11 | SLL `<<32` | `ffffffff` | x19 | SRA `>>>32` | `ffffffff` |
| x12 | SLT `-1 < 0` | `00000001` | x20 | SRA `>>>31` | `ffffffff` |
| x13 | SLTU `0xFFFFFFFF < 0` | `00000000` | x21 | OR | `ffff55ff` |
| x14 | XOR | `ff0000ff` | x22 | AND | `00ff5500` |
| x15 | SRL `>>1` | `7fffffff` | | | |

**15개 전부 RISC-V 명세와 일치합니다.** ADD 가 `0x00000000` 인 것은 정상입니다 —
`0xFFFFFFFF + 1` 이 33비트가 되면서 상위 1비트가 버려지고, RISC-V 는 정수 오버플로를 예외 없이 wrap 합니다.

시나리오 설계와 명령어 인코딩은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 참고.

![명령어 인코딩 표](docs/instruction_encoding_table.png)

### I-type · IL-type 전체 동작

![I-type / IL-type 파형](docs/wave_itype_full.png)

명령 22개가 **RISC-V 명세와 전부 일치**한다. 쌍으로 넣어 비교한 것들:

| 쌍 | 입력 | 결과 | 확인하는 것 |
|---|---|---|---|
| `SLTI` / `SLTIU` | x17 = −1, imm 0 | `1` / `0` | signed ↔ unsigned 비교 |
| `SRLI` / `SRAI` | x15 = `0x80000001`, 5칸 | `04000000` / `fc000000` | 0 채움 ↔ 부호 채움 |
| `LB` / `LBU` | 같은 주소 | 부호 확장 ↔ 0 확장 | |

**12/03 에 잡은 ALU 버그 3건이 돌아오지 않았는지가 한 화면에서 확인된다.**

### 데이터 메모리 — SW 한 번이 4칸에 흩어진다

![SW 데이터 흐름](docs/wave_sw_dataflow.png)

`sw x11, 9(x3)` → `daddr = 12`, `dwdata = 0xF8000000` → `[12]=00 [13]=00 [14]=00 [15]=f8`.
**낮은 주소에 하위 바이트**(리틀 엔디안). 저장 단위가 바이트라서 명령어는 "몇 칸을 건드리냐"
만 다르다.

## 배운 점

**1. 비트 패턴과 해석은 별개다**

`-1` 은 2의 보수로 `0xFFFFFFFF` 이고, `-32'h01` · `32'hFFFFFFFF` · `-1` · `-32'sh1` 이 전부 같은 비트다.
하드웨어에는 "음수" 라는 게 없고, **`signed`/`unsigned` 는 연산자가 그 비트를 어떻게 읽을지**를 정할 뿐이다.

```systemverilog
a = 32'hFFFFFFFF;
a < 5             // 0   unsigned 해석: 4294967295 < 5
signed'(a) < 5    // 1   signed 해석:   -1 < 5
a >>> 1           // 0x7fffffff   a 가 unsigned 라 논리 시프트
signed'(a) >>> 1  // 0xffffffff   산술 시프트
```

ALU 버그 3건이 전부 여기서 나왔다. 레지스터에 든 비트는 맞았고 **ALU 가 그 비트를 잘못 읽은 것**이다.
폭이 달라질 때(12비트 immediate → 32비트)는 비트 자체가 달라지므로, I-type 을 구현할 때 다시 나올 주제다.

**2. `always_ff` 는 "이 변수는 이 블록만 쓴다" 는 약속이다**

VCS 로 환경을 옮기자 `Error-[ICPD] Illegal combination of drivers` 가 났다.
TB 가 계층 참조로, 모듈 `initial` 이, `always_ff` 가 — **세 곳이 `register_file` 을 쓰고 있었다.**
`initial` 도 별개 프로세스라 드라이버로 센다.

**같은 코드가 Vivado xsim 에서는 나흘 내내 통과했다.** 12/02 에 중복 선언을 VCS 는 경고로,
iverilog 는 에러로 처리한 것과 같은 종류다 — **"한 시뮬레이터에서 통과" 는 맞다는 증거가 아니다.**

**3. 작은 양수만 넣으면 절반의 연산은 검증되지 않는다**

레지스터 초기값이 `x_i = i` 면 전부 작은 양수다. 그 상태로는
**SLT 와 SLTU 가 같은 결과**, **SRA 와 SRL 이 같은 결과**, 시프트량 32 이상을 못 본다.
먼저 `SUB` 로 `-1` 을 만들어야 나머지가 드러난다. 이것이 **경곗값 설계**의 핵심이었다.

**4. 조합 경로는 리셋 중에도 살아 있다**

`register_pc` 에는 리셋이 있어 PC 가 0 에 고정되지만, 그 때문에 **같은 명령어가 계속 디코드되고**
`rf_we = 1` 이 리셋 내내 유지된다. 리셋은 "정지" 가 아니라 "플립플롭 초기화" 일 뿐이다.

![리셋 중 제어 신호](docs/wave_reset_issue.png)

**5. 비트 연산자와 논리 연산자**

`^` `|` `&` 는 **자리별**로 계산하고 결과도 32비트다. 자리올림이 없어 가산기보다 훨씬 작고 빠르다.
`&&` `||` 로 잘못 쓰면 **1비트 결과**가 나오는데, 32비트에 대입되며 `32'd1` 로 확장돼 **에러 없이 통과**한다.
반대로 `SLT`/`SLTU` 는 비교 결과 1비트가 `32'd0`/`32'd1` 로 확장되는 것이 명세대로다.

---

- 모듈 중복 확인: [`docs/module_map.md`](../docs/module_map.md)
- 전체 인덱스: [`README.md`](../README.md)

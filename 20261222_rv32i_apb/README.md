# 20261222_rv32i_apb — APB GPIO 보드 동작 (Basys-3)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-22 |
| 언어 | SystemVerilog · C |
| 출처 | 수업 |
| 상태 | **보드 동작 확인** — 스위치 입력 → LED 출력 |
| 도구 | Vivado (합성 · 구현 · 비트스트림) · Basys-3 |

[`20261217_rv32i_m_apb`](../20261217_rv32i_m_apb/) 에서 만든 APB 버스와 GPO · GPI Completer 를
**VCS 에서 Vivado 로 옮기고 실제 보드에 올린** 단계입니다.
C 로 쓴 프로그램이 버스를 거쳐 보드의 스위치를 읽고 LED 를 켭니다.

## 소프트웨어 — C 가 레지스터를 직접 때린다

```c
volatile unsigned int *gpo_ddr = (volatile unsigned int *)0x20000000u;
volatile unsigned int *gpo_odr = (volatile unsigned int *)0x20000004u;
volatile unsigned int *gpi_ddr = (volatile unsigned int *)0x20001000u;
volatile unsigned int *gpi_idr = (volatile unsigned int *)0x20001004u;

*gpo_ddr = 0xFF;      // 8핀 전부 출력으로
*gpo_odr = 0xA5;      // 초기 패턴
*gpi_ddr = 0xFF;      // 8핀 전부 입력으로

while (1) {
    read_sw  = *gpi_idr;   // 스위치 읽기
    *gpo_odr = read_sw;    // LED 에 그대로
    delay_ms(500);
    *gpo_odr = 0x00;       // 끄기
    delay_ms(500);
}
```

전체 소스: [`sw/gpio_blink.c`](sw/gpio_blink.c)

**`volatile` 이 핵심입니다.** 없으면 컴파일러가 `*gpo_odr = 0xA5;` 다음 `*gpo_odr = read_sw;` 를 보고
"앞의 대입은 어차피 덮이니 지워도 된다"고 판단합니다. 주변장치 레지스터는 **쓰는 행위 자체가 동작**이라
읽기·쓰기를 하나도 빼먹으면 안 됩니다.

`delay_ms` 의 `for` 변수에도 `volatile` 이 붙어 있습니다. 안 그러면 **빈 루프가 통째로 사라집니다.**

> 주소값이 소프트웨어에 **상수로 박혀 있다**는 점이 이 단계의 의미입니다.
> 하드웨어에서 정한 메모리 맵과 C 코드의 숫자가 **어긋나면 아무 일도 안 일어납니다** —
> 버스 설계와 소프트웨어가 같은 약속을 공유해야 합니다.

### 주소가 하드웨어까지 내려가는 경로

`0x2000_1004` (= `gpi_idr`) 하나를 끝까지 따라가면:

| 비트 | 값 | 누가 보나 | 결과 |
|---|---|---|---|
| `addr[31:28]` | `0010` | `addr_dec` | 주변장치 영역 |
| `addr[15:12]` | `0001` | `addr_dec` | **GPI** → `PSELx[2] = 1` |
| `PADDR[11:0]` | `0x004` | `apb_gpi` 내부 | **IDR** 레지스터 |

`0x2000_0000` 은 `addr[15:12] = 0000` 이라 `PSELx[1]` (GPO) 로 갑니다.
**C 의 `0x20000000` / `0x20001000` 차이가 `addr[15:12]` 한 니블**이고, 그게 장치를 가릅니다.

### 컴파일 결과 (45 instr)

```
0ff00793   li   a5, 255          ; 0xFF
20000737   lui  a4, 0x20000      ; a4 = gpo_ddr
00f72023   sw   a5, 0(a4)        ; *gpo_ddr = 0xFF
0a500693   li   a3, 165          ; 0xA5
00d72223   sw   a3, 4(a4)        ; *gpo_odr = 0xA5
20001737   lui  a4, 0x20001      ; a4 = gpi_ddr
00f72023   sw   a5, 0(a4)        ; *gpi_ddr = 0xFF
...
00092783   lw   a5, 0(s2)        ; read_sw = *gpi_idr
00f42023   sw   a5, 0(s0)        ; *gpo_odr = read_sw
f6dff0ef   jal  ra, delay_ms
00042023   sw   zero, 0(s0)      ; *gpo_odr = 0
fe5ff06f   j    loop
```

`lui` + `addi` 로 32bit 주소를 만드는 것이 그대로 보입니다 —
I-type imm 이 12bit 뿐이라 상위 20bit 는 `lui` 가 맡습니다.

## VCS → Vivado 로 되돌리면서 고친 것

12/07 에 Vivado → VCS 로 옮기며 정리해둔 함정을 **반대 방향으로 밟았습니다.**

| 파일 | 수정 | 이유 |
|---|---|---|
| `pkg/rv32i_pkg.sv` | `` `define SIM_ROM ``, `` `define VCS `` 주석 처리 | Vivado 경로로 돌아옴 |
| `instruction_mem.sv` | `$readmemh("rv32i_instr.rom", ...)` 를 매크로 밖에 추가 | Vivado 는 프로젝트 기준 상대 경로 |
| `tb_rv32i.sv` | `always #5 clk` 를 `` `ifdef VCS `` 밖으로 | VCS 전용 블록 안에 있어 xsim 에서 클럭이 안 돌았음 |
| `tb_rv32i.sv` | `.GPO(GPO), .GPI(GPI)` 로 실제 신호 연결 | 열어두면 보드 동작을 못 봄 |

**클럭 생성이 `` `ifdef VCS `` 안에 들어 있는 것**이 가장 걸리기 쉬운 자리입니다 —
컴파일은 되는데 파형이 전부 멈춰 있습니다.

## 보드 연결 (Basys-3)

```
clk      W5          100 MHz
rst_n    V17         슬라이드 스위치 (active-low)
GPI[7:0] V2 T3 T2 R3 W2 U1 T1 R2      슬라이드 스위치 SW0 ~ SW7
GPO[7:0] U16 E19 U19 V19 W18 U15 U14 V14   LED LD0 ~ LD7
```

제약 파일: [`constrs/Basys-3-Master.xdc`](constrs/Basys-3-Master.xdc)

`delay_ms` 의 주석에 **`100MHz, CPI = 3`** 이 적혀 있습니다 — 멀티 사이클이라 명령어당 3~5클럭이고,
루프 반복 수를 그 기준으로 잡아 0.5초를 맞췄습니다. **CPU 구조가 소프트웨어 타이밍에 그대로 드러나는**
지점입니다.

## 바뀐 RTL

| 파일 | 수정 |
|---|---|
| `apb_gpi.sv` | `PRDATA = {24'd0, idr & ddr}` → `{24'd0, idr}` (읽기 마스킹 제거) |
| `apb_gpio.sv` | 신규 — 빈 스켈레톤 (입출력 겸용 GPIO, 작업 예정) |

나머지 RTL 은 [`20261217_rv32i_m_apb`](../20261217_rv32i_m_apb/) v3 와 동일합니다.

## 남은 것

- [ ] `apb_gpio` 구현 — DDR 로 핀마다 입력/출력을 고르는 겸용 포트
- [ ] Completer 추가 — FND · UART
- [ ] `PSTRB` 미구현 — `sb`/`sh` 가 버스를 통해서는 바이트 단위로 안 나감
- [ ] 보드 동작 영상 또는 사진

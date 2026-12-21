# 20261217_rv32i_m_apb — APB 버스 (진행중)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-17 ~ 12-21 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | **진행중** — v3 (12/21). 소프트웨어 검증 예정 |

멀티 사이클 CPU([`20261216_rv32i_multi`](../20261216_rv32i_multi/))에 **APB 버스**를 붙이는 작업의 시작입니다.
지금까지는 CPU 가 `data_mem` 과 직접 배선돼 있었는데, 그 사이에 버스를 넣어
**주변장치 여러 개를 주소로 골라 쓰는 구조**로 바꿉니다.

## v1 에서 바뀐 것 (12/16 멀티 사이클 대비)

| 파일 | 변경 |
|---|---|
| `apb_requester.sv` | 신규 — FSM + `addr_dec` + `mux_8x1` |
| `apb_data_mem.sv` | 신규 — `data_mem` 을 APB Completer 포트로 교체 |
| `rv32i.sv` | CPU · requester · completer 배선 추가 |
| `rv32i_cpu.sv` | `drdata/daddr/dwdata/dwe` → `rdata/addr/wdata/wreq/rreq` |
| `rv32i_control_unit.sv` | `dwe` 제거, `wreq`/`rreq` 추가. **`MEM` 이 `READY` 를 기다리도록 변경** |
| `rv32i_datapath.sv` | 포트 이름 변경 |
| 전체 | 리셋이 `rst`(active-high) → `rst_n`(active-low, APB `PRESETn` 과 맞춤) |

`data_mem.sv` 는 `apb_data_mem.sv` 로 대체되어 빠졌습니다.

## 역할 이름 — Requester / Completer

AMBA 5 APB 에서 쓰는 이름입니다. 예전 문서의 Master / Slave 에 대응합니다.

- **Requester** — 전송을 시작하는 쪽. 여기서는 CPU 측
- **Completer** — 주소를 받아 응답하는 쪽. 주변장치

## 구조

![블록 다이어그램](docs/block_diagram_apb_v3.png)

```
CPU ──(addr, wdata, wreq, rreq)──> apb_requester ──(PADDR, PWDATA, PWRITE, PENABLE)──> Completer x6
    <──(rdata, READY)──────────────             <──(PRDATA0..5, PREADY[5:0])──────────
                                        ├── addr_dec   : 주소 -> PSELx, mux_sel
                                        └── mux_8x1    : PRDATAn -> rdata, PREADYn -> READY
```

**Completer 가 늘어도 CPU 쪽 배선은 안 바뀝니다.** `addr_dec` 와 `mux_8x1` 만 늘어납니다 —
버스를 두는 이유가 이것입니다.

### 전송 FSM — IDLE / SETUP / ACCESS

APB 는 한 전송이 **두 사이클**입니다.

| 상태 | 하는 일 |
|---|---|
| `IDLE` | 요청 대기. `wreq`/`rreq` 가 오면 `SETUP` |
| `SETUP` | `PSELx` 만 1, `PENABLE` 은 0. 주소·쓰기데이터를 띄우는 한 사이클 |
| `ACCESS` | `PENABLE` 도 1. Completer 가 `PREADY` 를 올릴 때까지 **머무름** |

`ACCESS` 에서 `PREADY` 를 기다리는 것이 핵심입니다 — 느린 주변장치가 있으면
**wait state 가 자동으로 늘어납니다.** 연속 요청이면 `IDLE` 을 거치지 않고 `SETUP` 으로 바로 갑니다.

### 주소 맵 (`addr_dec` 기준)

| `addr[31:28]` | `addr[15:12]` | `PSELx` | `mux_sel` |
|---|---|---|---|
| `0001` | — | `PSELx[0]` | `000` |
| `0010` | `0000` | `PSELx[1]` | `001` |
| `0010` | `0001` | `PSELx[2]` | `010` |
| `0010` | `0010` | `PSELx[3]` | `011` |
| `0010` | `0011` | `PSELx[4]` | `100` |
| `0010` | `0100` | `PSELx[5]` | `101` |

**2단 디코드**입니다. 상위 4비트로 큰 영역을 먼저 가르고, `0010` 영역 안에서
`addr[15:12]` 로 주변장치를 다시 가릅니다. 메모리 영역과 주변장치 영역을 떼어놓는 흔한 방식입니다.

`mux_8x1` 이 `PRDATA` 와 `PREADY` 를 **같은 `sel` 로** 고르는 점이 중요합니다 —
읽은 데이터와 "준비됐다" 신호가 같은 Completer 에서 와야 하기 때문입니다.

## v2 에서 추가된 것 (12/18)

### 1. Requester 가 전송 정보를 직접 들고 있게 됨

v1 은 CPU 의 `addr`·`wdata` 를 **그대로 통과**시켰습니다(`assign PADDR = addr;`).
v2 는 `IDLE` 에서 요청을 받는 순간 **Requester 안의 레지스터에 적어두고**,
전송이 끝날 때까지 그 값을 내보냅니다.

```systemverilog
IDLE : begin
    PWRITE_next = 1'b0;
    if (wreq|rreq) begin
        PADDR_next  = addr;      // 전송 시작 시점에 캡처
        PWDATA_next = wdata;
        if (wreq) PWRITE_next = 1'b1;
    end
end
```

APB 는 전송 하나에 최소 2클럭이 들고 `PREADY` 를 기다리므로, **주소·데이터가 유지돼야 하는
구간이 CPU 의 한 상태보다 길어집니다.** 그 구간을 CPU 쪽 레지스터로 버티게 하면
CPU 설계가 버스 사정에 끌려갑니다. **브리지가 자기 전송은 자기가 들고 있는 것**이 정석입니다.

`PWRITE` 도 같이 레지스터로 바뀌었습니다. v1 은 `wreq` 에서 조합으로 만들었는데,
전송 중에 `wreq` 가 내려가면 `PWRITE` 가 같이 흔들립니다.

### 2. `PSELx` 를 FSM 상태로 게이팅

`addr_dec` 에 `enable` 포트가 생겼고, `SETUP`·`ACCESS` 에서만 1 입니다.

```systemverilog
SETUP  : begin PENABLE = 1'b0; psel_enable = 1'b1; end
ACCESS : begin PENABLE = 1'b1; psel_enable = 1'b1; end
```

v1 은 `addr` 만 보고 디코드해서, **전송이 없는 동안에도 `PSELx` 가 올라가 있었습니다.**
APB 스펙상 `PSELx` 는 그 Completer 를 향한 전송 중에만 1 이어야 합니다.

디코드 입력도 `addr` → `PADDR` 로 바뀌었습니다. 1번에서 잡아둔 값을 보므로
**전송 내내 선택된 Completer 가 고정**됩니다.

### 3. `wreq`/`rreq` 를 `READY` 로 게이팅

```systemverilog
MEM: begin
    ...
    if (!READY) begin
        if (opcode == OP_STYPE) wreq = 1'b1;
        else                    rreq = 1'b1;
    end
end
```

요청 신호가 **전송이 끝나는 순간 내려갑니다.** v1 은 `MEM` 에 머무는 내내 1 이라,
Requester 가 `ACCESS` 를 빠져나올 때 "다음 요청이 또 있다"로 읽을 여지가 있었습니다.

### 4. 스택을 RAM 영역으로 이동

`rv32i_instr.rom` 의 첫 명령이 바뀌었습니다.

```
v1:  10000113   addi sp, zero, 256          -> sp = 0x0000_0100
v2:  10000137   lui  sp, 0x10000            -> sp = 0x1000_0000
     10010113   addi sp, sp,  256           -> sp = 0x1000_0100
```

**주소 맵과 프로그램을 맞춘 것**입니다. `addr_dec` 는 `addr[31:28] == 0001` 을 RAM 으로
보는데, v1 의 `0x0000_0100` 은 어느 영역에도 안 들어갔습니다.

> 메모리 맵을 먼저 정하면 **프로그램의 주소도 거기에 맞춰야** 한다는 것 —
> 버스를 붙이면서 처음 생기는 제약입니다. 버스 없이 `data_mem` 에 직결돼 있을 때는
> 주소가 0번지부터 시작해도 아무 문제가 없었습니다.

## v3 에서 추가된 것 (12/21)

Completer 를 **RAM 하나에서 셋으로** 늘렸습니다 — `apb_data_mem` · `apb_gpo` · `apb_gpi`.
버스를 넣은 이유가 여기서 처음 드러납니다. **CPU 쪽 배선은 한 줄도 안 바뀌었습니다.**

### 1. GPO — DDR + ODR, 비트별 tri-state

```systemverilog
localparam logic [7:0] ADDR_DDR = 12'h000, ADDR_ODR = 12'h004;

genvar i;
generate
    for (i = 0; i < 8; i = i + 1)
        assign GPO[i] = (ddr[i]) ? odr[i] : 1'bz;
endgenerate
```

레지스터 두 개로 역할을 나눴습니다.

| 레지스터 | 주소 | 역할 |
|---|---|---|
| `ddr` (Data Direction) | `+0x000` | 그 핀을 **구동할지 말지** |
| `odr` (Output Data) | `+0x004` | 구동한다면 **어떤 값**으로 |

`ddr[i] = 0` 인 핀은 `1'bz` 로 띄웁니다. **드라이브를 놓는 것**이라
바깥에서 풀업·풀다운으로 값을 정하거나 다른 장치가 그 선을 쓸 수 있습니다.
MCU 의 GPIO 가 핀마다 입력/출력을 고를 수 있는 것이 이 구조입니다.

### 2. GPI — 2단 동기화기

```systemverilog
always_ff @(posedge PCLK, negedge PRESETn) begin
    if (!PRESETn) begin
        idr       <= 8'h00;
        gpi_sync1 <= 8'h00;
    end else begin
        gpi_sync1 <= gpi_sync0;   // 1단
        idr       <= gpi_sync1;   // 2단
    end
end
```

**외부 입력은 `PCLK` 과 아무 위상 관계가 없습니다.** 버튼·스위치가 언제 바뀔지
알 수 없으니 셋업·홀드를 보장할 방법이 없고, 플립플롭이 메타스테이블에 빠질 수 있습니다.

플립플롭 두 단을 거치면 1단에서 흔들린 값이 **다음 클럭까지 안정될 시간**을 벌어
2단에서는 0 이나 1 로 확정됩니다. 전형적인 CDC 처리입니다.

> 시뮬레이터는 메타스테이빌리티를 모델링하지 않아 **파형으로는 1단만 있어도 똑같이 보입니다.**
> 실제 보드에서만 드러나는 차이입니다.

`ddr` 로 읽을 핀을 고르는 것도 GPO 와 같습니다 — `idr & ddr` 로 내보내,
방향이 입력이 아닌 핀은 0 으로 읽힙니다.

### 3. 주소 디코드가 3단이 됨

```
addr[31:28]   영역      0001 = RAM · 0010 = 주변장치
addr[15:12]   장치      0000 GPO · 0001 GPI · ...        <- addr_dec, PSELx
PADDR[11:0]   레지스터  0x000 DDR · 0x004 ODR/IDR        <- 장치 내부
```

버스가 고르는 것은 **장치까지**이고, 그 안에서 **어느 레지스터인가**는 장치가 스스로 정합니다.
Completer 를 하나 더 붙여도 `addr_dec` 에 줄 하나만 늘면 되는 이유입니다.

### 4. RAM 깊이·주소 폭 파라미터화

```systemverilog
parameter DEPTH   = 256,
parameter A_WIDTH = $clog2(DEPTH) - 1
...
input  logic [A_WIDTH:0] PADDR,
logic  [7:0] data_memory[0:DEPTH-1];
```

`rv32i.sv` 가 `PADDR[RAM_A_WIDTH:0]` 만 넘기므로 **영역 비트가 자동으로 떨어집니다.**
v2 는 `PADDR[23:0]` 을 고정으로 넘겨서 `DEPTH` 를 바꾸면 주소 폭이 따라오지 않았습니다.

미구현 Completer 자리도 `.PREADY({3'b000, PREADY[2:0]})` 으로 0 에 묶었습니다.

## 남은 것

- [ ] **소프트웨어 검증** — GPO · GPI 를 읽고 쓰는 프로그램을 작성해 `.rom` 으로 돌리기 (12/22 예정)
- [ ] Completer 추가 — GPIO / FND / UART (현재 RAM · GPO · GPI 3개)
- [ ] `PSTRB` 미구현 — `sb`/`sh` 가 버스를 통해서는 바이트 단위로 안 나감
- [ ] 연속 전송(`ACCESS` → `SETUP`) 경로 — 지금은 `IDLE` 에서만 캡처하므로 버스트를 쓰려면 보강 필요

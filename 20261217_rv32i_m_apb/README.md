# 20261217_rv32i_m_apb — APB 버스 (진행중)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-17 ~ 12-18 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | **진행중** — v2 (12/18). 작성 중 |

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

## 남은 것

- [ ] Completer 측 RTL — GPO / GPI / GPIO / FND / UART (현재 RAM 하나만)
- [ ] `PSTRB` 미구현 — `sb`/`sh` 가 버스를 통해서는 바이트 단위로 안 나감
- [ ] 연속 전송(`ACCESS` → `SETUP`) 경로 — 지금은 `IDLE` 에서만 캡처하므로 버스트를 쓰려면 보강 필요
- [ ] 시뮬레이션 검증 (작성 중)

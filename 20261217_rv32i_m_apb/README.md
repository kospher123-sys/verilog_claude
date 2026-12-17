# 20261217_rv32i_m_apb — APB 버스 (진행중)

| 항목 | 내용 |
|---|---|
| 날짜 | 2026-12-17 |
| 언어 | SystemVerilog |
| 출처 | 수업 |
| 상태 | **진행중** — 개념 위주 수업, 코드는 초반 |

멀티 사이클 CPU([`20261216_rv32i_multi`](../20261216_rv32i_multi/))에 **APB 버스**를 붙이는 작업의 시작입니다.
지금까지는 CPU 가 `data_mem` 과 직접 배선돼 있었는데, 그 사이에 버스를 넣어
**주변장치 여러 개를 주소로 골라 쓰는 구조**로 바꿉니다.

## 이 폴더에 있는 것

`rtl/apb_requester.sv` **하나뿐**입니다.
나머지 RTL(`rv32i_*.sv`, `data_mem.sv`, `instruction_mem.sv`, `pkg/`, `tb/`)은
**12/16 버전과 바이트 단위로 동일**해서 중복 저장하지 않았습니다 —
[`20261216_rv32i_multi`](../20261216_rv32i_multi/) 를 그대로 보면 됩니다.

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

## 남은 것

- [ ] `always_comb` 출력 블록이 **비어 있음**(59~61행) — `PADDR`, `PWDATA`, `PWRITE`, `PENABLE` 이 아직 구동되지 않음
- [ ] 52행 괄호 짝이 안 맞음: `if(!(wreq|rreq)))` — 닫는 괄호 하나 초과, 컴파일 안 됨
- [ ] Completer 측 RTL 없음
- [ ] CPU 의 `data_mem` 직결을 APB 경유로 교체
- [ ] `PSELx` 가 `apb_requester` 포트에는 있지만 `addr_dec` 출력을 `.*` 로 받는 구조 — 연결 확인 필요

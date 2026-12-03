# CHANGELOG — fifo_sv

이 폴더는 **RTL 을 직접 설계한 유일한 폴더**입니다. 그래서 자작 TB 와 수업 TB 비교가 아니라
**설계 리뷰 기록**입니다.

## v1 — 2026-11-10 작성, 2026-12-03 검증

```
fifo_sv (DEPTH=4, 8bit)
├── register   — ram[0:3], 동기 쓰기 / 조합 읽기
└── controll   — wptr · rptr · full · empty, push/pop 2비트 case
```

### 검증 결과 (iverilog 12.0, 레퍼런스 모델 대조)

소프트웨어 큐를 레퍼런스 모델로 두고 매 사이클 `pop_data` · `full` · `empty` 를 비교했다.

| 테스트 | 결과 |
|---|---|
| 가득 채우기 / 넘치게 push (5회) | 통과 |
| 전부 빼기 / 빈 상태 pop (5회) | 통과 |
| wrap-around 교대 12회 | 통과 |
| 동시 push+pop (빈 / 중간 / 가득) | 통과 |
| 랜덤 1000회 | 통과 |
| **합계** | **검사 2542건, 불일치 0건** |

잘된 점:
- `2'b11`(동시 push·pop) 을 **empty / full / 중간** 세 경우로 나눠 처리한 것이 정확하다
- `full` 을 별도 플래그로 둬서 **DEPTH 4 를 전부 사용한다.** 한 칸을 희생해 `wptr == rptr` 로 empty 를
  판정하는 흔한 구현보다 용량 효율이 좋다

### 발견된 문제점 (미수정)

**1. `fifo_sv` 에 `DEPTH` 파라미터가 없다**

```
fifo_sv #(.DEPTH(8)) DUT(.*);
→ error: parameter `DEPTH` not found      (실측)
```

`register` 와 `controll` 에만 `DEPTH` 가 있어 **top 에서 깊이를 바꿀 수 없다.**
top 의 `logic [1:0] w_wptr, w_rptr;` 도 2비트로 하드코딩돼 있다.

**2. `DEPTH_BIT` 가 `parameter` 다 (`localparam` 이어야 한다)**

```
register #(.DEPTH(4), .DEPTH_BIT(3)) U(.*);
→ 컴파일 통과                               (실측)
```

`DEPTH` 에서 유도되는 값이므로 외부에서 덮어쓸 수 있으면 안 된다.

**3. `pop_data` 읽기 타이밍 계약이 문서화되지 않았다**

```
posedge 전 pop_data = aa    <- 이번에 꺼내지는 값
posedge 후 pop_data = bb    <- 이미 다음 값
```

`pop` 을 걸기 **전 또는 중에** 읽어야 한다. 엣지 이후에 읽는 소비자는 **한 칸 건너뛴 값**을 쓴다.
포트 주석이나 README 에 명시가 필요하다.

**4. `case` 에 `default` 가 없다** — 모든 next 값을 앞에서 초기화했으므로 latch 는 생기지 않지만,
`always_comb` + `default` 없는 `case` 는 린트 경고 대상이고 `2'b00` 이 명시돼 있지 않다.

**5. `ram` 이 리셋되지 않는다** — 첫 push 전 `pop_data` 는 x 다. FIFO 로서는 정상이지만
"empty 일 때 `pop_data` 를 믿지 말라" 는 계약이 역시 문서화되어야 한다.

**6. `pop_data` 가 조합 출력이다** — DEPTH 가 커지면 FPGA 에서 Block RAM 을 쓸 수 없고
LUT 기반 distributed RAM 으로 합성돼 면적·타이밍이 나빠진다.
(`20261202_dedicated_cpu1` 의 register file 과 같은 트레이드오프 →
[그쪽 CHANGELOG](../../20261202_dedicated_cpu1/versions/CHANGELOG.md) 의 주제 3 참고)

### 검증으로 답할 수 없었던 것 — 사양 선택

`full=1` 에서 push 와 pop 이 동시에 오면 **pop 만 수행하고 push 를 조용히 버린다**
(`enable = push & (~full)` 과 일관).

이것은 **수업에서 기획하면서 정해둔 의도된 동작**이다. 다만 레퍼런스 모델을 이 선택에 맞춰 만들었으므로,
위의 "불일치 0건" 은 **"자기 명세대로 동작한다"** 는 뜻이고 그 명세가 옳은지는 검증 범위 밖이다.

### 알게 된 것 — NBA 가 받쳐주고 있었다

`full=1` 이면 `wptr == rptr` 이다. 그 상태에서 push·pop 을 둘 다 수행하면
**같은 주소에 쓰면서 그 주소를 읽는다.**

- 지금은 **조합 읽기 + NBA 쓰기**라서 읽기가 **구값(가장 오래된 값)** 을 돌려준다 → 올바르다
- **운이 좋은 것이 아니라 NBA 덕분이다.** blocking 대입이었다면 순서에 따라 값이 갈린다
- `pop_data` 를 동기 읽기(BRAM)로 바꾸면 read-during-write 동작이
  BRAM 설정(`READ_FIRST` / `WRITE_FIRST` / `NO_CHANGE`)에 따라 달라진다 → **이식성 함정**

---

## TODO — v2 재설계: `full`(상태) → `ready`(허가)

> 2026-12-03 에 방향만 정하고 미룬 작업. 시간이 날 때 진행.

### 왜 하는가

"`full` 일 때 pop 한 자리에 push 를 채우면 되지 않나" 라는 의문에서 출발했다.
그런데 **`enable` 한 줄을 고치는 것으로는 아무도 그 기능을 쓸 수 없다.**

`full=1` 에서 push 를 허용해도, 생산자가 보는 신호는 `full` 하나다.
**같은 사이클에 소비자가 pop 할지 생산자는 알 수 없다** (pop 은 반대쪽에서 온다).
그래서 생산자는 "pop 이 오겠지" 하고 투기적으로 넣어야 하고, 안 오면 데이터가 사라진다.

진짜 해법은 **신호의 의미를 바꾸는 것**이다.

```
full  = "지금 꽉 차 있다"            ← 상태. 같은 사이클의 pop 이 반영되지 않음
ready = "지금 push 해도 받아준다"     ← 허가. 같은 사이클의 pop 이 이미 반영됨  (ready = ~full | pop)
```

생산자는 `ready` 만 보고 안전하게 push 한다. 소비자의 pop 을 예측할 필요가 없다 — FIFO 가 반영해 준다.
이것이 **ready-valid 핸드셰이크**이고 AXI 의 `*_READY` 가 쓰는 관례다.
즉 이 작업은 단순 개선이 아니라 **인터페이스 설계 연습**이다.

### 정해야 할 것 3가지

- [ ] **1. 포트** — `full` 을 유지하면서 `ready` 를 추가할지, `full` 을 `ready` 로 교체할지
- [ ] **2. `enable`** — `push & (~full)` 을 어떻게 바꿀지
- [ ] **3. `full_next`** ← **가장 틀리기 쉬운 지점.**
      `2'b11` + full 에서 `wptr`·`rptr` 을 둘 다 올리면 **개수가 4 로 유지**되므로
      `full` 은 **1 로 남아야** 한다. v1 은 `full_next = 0` 이다 (v1 에서는 push 를 버리므로 그게 맞다)

### 같이 정리할 것

- [ ] 위 문제점 1~6 수정 (특히 1·2 는 쉽고 확실한 개선)
- [ ] `pop_data` 읽기 타이밍 계약을 포트 주석에 명시
- [ ] v1 과 v2 를 **같은 자극으로** 돌려 `full=1` + 동시 push·pop 에서 동작이 어떻게 갈리는지 비교
- [ ] read-during-write 같은 주소 케이스를 테스트에 명시적으로 포함

### 작업 방식

v2 RTL 은 직접 작성하고, 레퍼런스 모델을 새 명세로 바꿔 테스트하는 쪽은 도움을 받는다.
v1 검증에 쓴 TB 는 소프트웨어 큐 대조 방식이라 명세만 바꾸면 그대로 재사용된다.

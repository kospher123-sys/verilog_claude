# CHANGELOG — register8 class TB

`versions/tb_egister8_mine.sv` 는 수업 코드를 보지 않고 **직접 작성한 버전**,
`20261105_register8_sv.srcs/sim_1/new/tb_egister8.sv` 는 **수업 코드**입니다.

버그 수정 이력이 아니라, 두 TB 를 비교해 **내가 잘못 알고 있던 개념과 고칠 코딩 습관**을 정리한 기록입니다.

## DUT

```systemverilog
module register8 (input logic clk, reset, input logic [7:0] d, output logic [7:0] q);
    always_ff @(posedge clk, posedge reset) begin
        if (reset) q <= 0;
        else       q <= d;
    end
endmodule
```

1클럭 지연을 갖는 8비트 레지스터. 단순하지만 **"지연을 TB 가 어떻게 다루는가"** 를 보기에는 충분하다.

## 차이 요약

| # | 위치 | 자작 | 수업 | 주제 |
|---|---|---|---|---|
| 1 | `transaction` | `rand bit reset;` | `bit reset;` (**rand 제거**) | B |
| 2 | `driver.run()` | `get(tr); #1;` | **`@(negedge clk);`** `get(tr);` | C |
| 3 | `monitor.run()` | `@(posedge clk); #1;` | `@(posedge clk);` (**`#1` 제거**) | A |
| 4 | `scoreboad` | `if (tr.d == tr.q)` | `expected_q` + `first_flag` | A |
| 5 | `environment.run()` | 호출 없음 | **`drv.reset();`** | B |
| 6 | 종료 처리 | `join_any` 직후 집계 | `join_any` 뒤 **`#10`** 후 집계 | C |

---

## A. 지연을 어디서 처리하는가 — reference model (변경점 3 · 4) — 2026-12-03

```systemverilog
// 자작 — monitor 가 #1 뒤에 읽고, scoreboard 는 같은 트랜잭션 안에서 비교
@(posedge reg_vif.clk);  #1;
tr.d = reg_vif.d;  tr.q = reg_vif.q;
...
if (tr.d == tr.q) pass;

// 수업 — monitor 가 엣지 직후에 읽고, scoreboard 가 기대값을 따로 들고 있다
@(posedge reg_vif.clk);              // #1 없음 → NBA 전, 즉 이전 q 를 읽는다
tr.d = reg_vif.d;  tr.q = reg_vif.q;
...
if (first_flag) first_flag = 0;
else if (expected_q == tr.q) pass;
expected_q = tr.d;                   // 다음 비교를 위해 이번 d 를 저장
```

**질문** 두 방식 모두 이 DUT 에서는 PASS 가 나온다. DUT 가 2클럭 지연으로 바뀌면 어느 쪽이 깨지는가? 왜?

**내 답** 자작 쪽이 깨진다. scoreboard 가 DUT 의 실시간 출력을 기준으로 비교하기 때문에, d 와 q 의 타이밍이 달라지면
비교하는 값이 달라진다. d 를 넣고 2클럭 뒤에 q 가 갱신되는데 그때는 이미 새로운 d 를 입력 중일 수 있어 비교가 안 된다.
수업 버전은 d 가 DUT 에 입력될 때 값을 가져와 내부에 저장해 두고, q 가 갱신되면 그 값과 비교하므로
타이밍이 달라도 올바른 순서로 비교할 수 있다.

**맞음.** 용어로 정리하면 수업 방식은 **reference model**(golden model) 이다.
`expected_q = tr.d;` 는 **소프트웨어로 만든 플립플롭 한 단**이다. DUT 와 같은 동작을 TB 안에 한 번 더 만들어 두고
그 출력과 DUT 출력을 비교한다.

자작 방식은 모델이 없다. 대신 **`tr.d == tr.q` 라는 비교식 안에 DUT 의 지연이 암묵적으로 적혀 있다** —
"q 는 같은 샘플링 지점에서 d 와 같다" 는 가정이 그것이다.
가정이 코드에 명시되지 않고 비교식에 녹아 있으니, DUT 가 바뀌면 **어디를 고쳐야 할지 보이지 않는다.**

### 2클럭으로 확장하는 비용

```systemverilog
// 수업 방식 → 한 단 추가하면 끝
exp_q2 = exp_q1;
exp_q1 = tr.d;

// 일반형 (임의 지연)
exp_q.push_back(tr.d);
if (exp_q.size() > LATENCY) begin
    if (exp_q.pop_front() == tr.q) pass; else fail;
end
```

**비교 코드는 그대로이고 모델만 깊어진다.** 자작 방식은 비교식 자체를 다시 설계해야 한다.

`first_flag` 가 필요한 이유도 여기서 나온다 — 첫 트랜잭션에는 모델에 아직 기대값이 없다.
2단이면 2번을 건너뛰어야 하고, 큐로 쓰면 `size() > LATENCY` 조건이 그걸 자동으로 처리한다.
**즉 `first_flag` 는 큐 방식의 수동 버전이다.**

### `counter_256` 과의 모순이 풀린다

`counter_256` 에서는 수업 코드가 monitor 에 **`#1` 을 넣었고**, 여기서는 **뺐다.** 반대로 보이지만 원칙은 하나다.

| | 지연을 어디서 처리하나 | 확장성 |
|---|---|---|
| `counter_256` 의 `#1` | 샘플링 시점을 밀어서 **흡수** | 1클럭 지연에만 통한다 |
| `register8` 의 `expected_q` | **모델에 적는다** | 임의 지연으로 확장 |

**`register8` 의 수업 TB 가 `counter_256` 의 수업 TB 보다 구조가 좋다.**
`counter_256` 쪽은 scoreboard 가 `tr.counter == 0` 이라 사실상 모델이 없었고, 그래서 `#1` 로 타이밍을 맞춰야 했다.
같은 강의의 코드라도 완성도가 다르다. (`counter_256` 쪽은 그 위에 scoreboard 판정이 공허하다는 문제까지 있다 —
[`../../20261106_counter_sv/versions/CHANGELOG.md`](../../20261106_counter_sv/versions/CHANGELOG.md) 참고)

### 잘못 알고 있던 개념 (A)

- **scoreboard 를 "두 값을 비교하는 곳" 으로만 봤다.** scoreboard 는 **DUT 의 동작을 TB 안에 다시 구현해 둔 곳**이고,
  비교는 그 결과일 뿐이다. 모델이 없으면 비교식이 모델 역할을 몰래 맡는다
- **DUT 의 지연을 "샘플링 시점으로 맞추는 것" 으로 처리했다.** 지연은 **모델의 깊이**로 표현해야 확장된다

---

## B. `rand` 는 무엇에 붙이는가, 그리고 검증되지 않은 분기 (변경점 1 · 5) — 2026-12-03

```systemverilog
// (1) transaction — 자작에만 rand 가 붙어 있다
rand bit reset;

// (2) driver — 양쪽 다 reset 을 0 으로 고정한다. tr.reset 을 쓰지 않는다
reg_vif.reset = 0;
reg_vif.d     = tr.d;

// (3) environment.run() — 수업에만 있는 한 줄
drv.reset();
```

**질문** 자작 TB 를 돌리면 DUT 의 `if (reset) q <= 0;` 분기는 몇 번 실행되는가? 그 결과가 pass/fail 에 어떻게 나타나는가?

**내 답** 한 번도 안 된다. driver 에서 항상 0을 입력하고 있으니까. (pass/fail 쪽은 답하지 못함)

**앞부분 맞음 — 0회다.**

**pass/fail 에는 아무 일도 나타나지 않는다.** scoreboard 는 `tr.d == tr.q` 만 보고, 데이터 경로는 정상이므로 전부 pass 다.

```
pass count :  10      (또는 9 — 변경점 6 참고)
fail count :   0
```

**fail 0 인데 reset 경로는 한 번도 실행되지 않았다.**
`counter_256` 의 뿌리 2 — "조용히 지나가면 괜찮다" — 가 그대로 재발했다.
그때는 `rst` 가 0 에 고정돼 자극이 안 들어갔고, 이번엔 `reset` 이 0 에 고정돼 분기가 안 돌았다.

### `rand` 가 만드는 착각

```systemverilog
rand bit reset;     // 선언만 보면 "reset 도 랜덤 검증 중" 으로 읽힌다
reg_vif.reset = 0;  // 그런데 driver 는 tr.reset 을 쓰지 않는다
```

`rand` 가 거짓말을 한다. 나중에 코드를 다시 볼 때 "reset 은 검증했지" 라고 넘어가게 된다.

### `counter_256` 과 반대인 이유

| | `counter_256` | `register8` |
|---|---|---|
| 수업 코드가 한 일 | `rand` **추가** | `rand` **제거** |
| driver 가 그 필드를 구동하나 | **구동한다** (`cnt_ifv.rst = tr.rst;`) | **구동하지 않는다** (`reset = 0;`) |

**원칙은 하나다 — `rand` 는 "driver 가 이 필드를 실제로 구동할 때" 붙인다.**
구동하지 않는 필드에 `rand` 를 붙이면 의도를 거짓으로 적는 것이다.
수업 코드가 `rand` 를 뺀 것은 **"reset 은 랜덤으로 검증하지 않는다, `drv.reset()` 으로 따로 한다"** 를 코드에 명시한 것이다.

### 커버리지로 이어지는 지점

한 문장으로: **"fail 0" 은 "버그 없음" 이 아니라 "그 경로를 안 건드렸음" 일 수 있다.**

이것이 SystemVerilog 에 **code coverage** 와 **functional coverage** 가 있는 이유다.
`if (reset)` 분기가 0회 실행됐다는 사실은 pass/fail 로는 절대 드러나지 않지만, branch coverage 를 켜면 즉시 보인다.
UVM 의 `covergroup` 을 배울 때 이 사례를 떠올릴 것.

### 잘못 알고 있던 개념 (B)

- **`rand` 를 "랜덤이면 좋으니 붙여두는 것" 으로 봤다.** `rand` 는 **driver 가 구동하는 필드에만** 붙인다.
  구동하지 않는 필드의 `rand` 는 검증 범위를 과장하는 거짓 표시다
- **pass/fail 집계가 검증 범위를 알려준다고 생각했다.** 알려주지 않는다. 실행되지 않은 분기는 집계에 나타나지 않는다

---

## C. driver 의 `#1` 과 종료 타이밍 (변경점 2 · 6) — 2026-12-03

```systemverilog
// 자작 driver
tr = new();
gen2drv_mbox.get(tr);
#1;                              // 클럭과 무관한 임의 지연
reg_vif.reset = 0;
reg_vif.d     = tr.d;

// 수업 driver
tr = new();
@(negedge reg_vif.clk);          // 주석: "여기서 negede쓴게 중요"
gen2drv_mbox.get(tr);
reg_vif.reset = 0;
reg_vif.d     = tr.d;
```

**negedge 에서 입력을 바꾸는 이유**: DUT 가 `posedge` 에서 데이터를 잡으므로, 입력은 **posedge 전에 안정돼 있어야** 한다.
negedge 에 바꾸면 반 사이클의 여유가 생긴다. `#1` 은 클럭 주기가 바뀌면 그 여유가 사라진다.

`counter_256` 주제 C-4 에서 본 것과 같은 패턴이다 — **`#1` 은 "타이밍이 맞는지 확신이 없을 때 일단 밀어보는" 흔적**이다.

### 종료 타이밍 (변경점 6)

```systemverilog
join_any
// 자작: 바로 집계 출력
$display("pass count : %d", scb.pass_cnt);

// 수업: #10 뒤 집계
#10;
$display(...);
```

`gen.run(10)` 이 끝나면 `join_any` 가 바로 풀린다. 그 시점에 **마지막 트랜잭션이 아직
monitor → scoreboard 를 통과하지 못했을 수 있다.**

`counter_256` 의 event 유실에서 본 "마지막 1건이 검사되지 않는다" 와 같은 현상이고 원인만 다르다
(그때는 event 유실, 이번엔 종료 타이밍).

### 잘못 알고 있던 개념 (C)

- **입력을 "언제든 바꿔도 되는 것" 으로 봤다.** DUT 가 잡는 엣지의 **반대 엣지**에서 바꾼다
- **`join_any` 가 "모두 정리되고 끝난다" 는 뜻으로 읽었다.** 하나라도 끝나면 바로 풀린다.
  파이프라인에 남은 트랜잭션은 그대로 버려진다

---

## 고칠 코딩 습관 (register8)

- **scoreboard 를 먼저 설계한다** — "DUT 를 TB 안에 어떻게 다시 구현할지" 를 정하고 나서 monitor 의 샘플링 시점을 정한다.
  순서가 반대면 비교식에 가정이 숨는다
- **`rand` 는 driver 가 구동하는 필드에만 붙인다** — 구동하지 않으면 붙이지 않는다
- **DUT 의 각 분기가 한 번은 실행되는지 확인한다** — pass/fail 로는 보이지 않는다. `if`/`case` 를 세어 본다
- **입력은 DUT 가 잡는 엣지의 반대 엣지에서 바꾼다** — `#1` 로 밀지 않는다
- **`join_any` 뒤에 파이프라인이 비워질 시간을 준다** — 마지막 트랜잭션을 버리지 않기 위해

## 남은 확인 사항

- [ ] 자작 TB 의 `pass count` 가 **10 인지 9 인지** 원격 서버(VCS)에서 확인.
      `join_any` 뒤 `#10` 이 없어 마지막 1건이 집계에서 빠질 수 있다.
      (iverilog 는 `mailbox`·`randomize()`·class 를 지원하지 않아 이 환경에서는 class TB 를 돌릴 수 없다)

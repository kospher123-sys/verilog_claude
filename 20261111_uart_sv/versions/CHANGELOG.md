# 20261111_uart_sv — 변경 기록

수업 코드(`tb_uart_sv.sv`)와 **백지에서 다시 짠 판**(`tb_uart_sv_trainig.sv`)을 놓고,
문답으로 "내가 잘못 알고 있던 개념" 과 "고칠 습관" 을 뽑은 기록이다.

---

## A. 두 판의 구조 차이

| | 수업 판 (404줄) | 자작 판 (285줄) |
|---|---|---|
| 데이터 복원 | `uart_receive` | `uart_receive` |
| start bit 검사 | **`uart_receive` 안에** | **`start_bit_time_check` 별도 task** |
| stop bit 검사 | `uart_receive` 안에 | **없음** |
| frame time 검사 | `uart_receive` 안에 | **없음** |
| 실행 방식 | 한 task 안에서 순차 | `fork ... join` 으로 두 task 병렬 |
| 결과 전달 | 인자 1개 + `tr_out` 직접 쓰기 3곳 | **인자만 2개** |

### 자작 판이 더 깔끔한가 — 단정하면 안 된다

task 를 분리하고 인자로만 결과를 내보낸 것은 **분명한 구조적 차이**다. 다만
**자작 판은 stop bit 과 frame time 을 아예 검사하지 않는다.** transaction 에
`stop_bit_error` / `frame_time_error` 필드 자체가 없다.

> **"분리를 잘한 것" 인지 "검사가 적어서 섞일 게 없었던 것" 인지는 구분해야 한다.**
> start bit 검사를 별도 task 로 뺀 것은 선택이지만, 나머지 둘은 애초에 안 했다.
> 검사를 추가했을 때도 분리가 유지되는지가 진짜 시험이다.

### 확인하지 않은 것 — 샘플링 시점

두 판의 비트 샘플링 표현이 다르다.

```systemverilog
// 수업 판
for (int i = 0; i < 8; i++) begin #(BAUD_TIME/2); receive_data[i] = tx; #(BAUD_TIME/2); end

// 자작 판
#(BAUD_TIME/2);
for (int i = 0; i < 8; i++) begin #(BAUD_TIME); receive_data[i] = tx; end
```

시작 기준점도 다르다 — 수업 판은 `@(!uart_vif.tx)`(start bit 하강), 자작 판은
`@(posedge uart_vif.clk)`. **두 판이 같은 시점을 샘플링하는지 시뮬레이션으로 확인하지 않았다.**
둘 다 통과했다면 보드 레이트 허용 오차 안에 들어온 것이고, 정확히 일치하는지는 별개 문제다.

- [ ] 두 판의 샘플링 시점을 파형으로 비교

---

## B. 문답 — monitor 가 역변환하는 이유

### 질문

`tr_in.tx_data` 와 `tr_out.tx_data` 가 같은 이름을 쓰는 이유는?

### 내 답

> receive task 가 인터페이스에서 tx 핀을 읽어 8비트 값을 만들어주고, 그 값을 저장할 곳으로
> tx_data 를 사용. tx_data 는 tr_in 에서 읽혔으니까 tr_out 에서는 사용되지 않고
> 타입이 같아서 **재활용**하는 것 같다

### 교정 — "재활용" 이 아니라 "비교 대상"

동작 서술은 맞다. 그런데 같은 이름을 쓰는 이유가 **우연히 남는 필드라서가 아니다.**

```
tr_in.tx_data   = TB 가 DUT 에 "보낸 값"
tr_out.tx_data  = tx 선에서 "복원한 값"
                  이 둘이 같아야 PASS
```

**같은 의미의 값이라 같은 이름**이다.

### 설계 순서

1. scoreboard 가 **무엇과 무엇을 비교할지** 먼저 정한다 — 보낸 8비트 vs 받은 8비트
2. 두 값의 **형태가 같은지** 본다 — 병렬 8비트 vs 직렬 1비트. 다르다
3. **어느 쪽을 변환할지** 정한다 — 관측 쪽(monitor)에서 역변환한다
4. 변환 결과를 담을 자리를 transaction 에 둔다 → `tr_out.tx_data`

**3번이 핵심이다.** 반대로 자극을 직렬화해 직렬 대 직렬로 비교할 수도 있다. 그러면
타이밍까지 완전히 일치해야 해서 과도하게 엄격해지고, 틀렸을 때 **"몇 번째 비트가 틀렸다"**
는 알아도 **"어떤 데이터가 틀렸다"** 는 모른다.

8비트 값으로 되돌려 비교하면 **데이터 정확성과 프로토콜 타이밍을 분리**할 수 있다.
수업 판의 `tr_out` 에 `tx_data` 와 별개로 `start_bit_error` / `stop_bit_error` /
`frame_time_error` 가 있는 게 그 구조다.

### 일반화 — register8 과 방향이 반대다

| | 누가 | 무엇을 |
|---|---|---|
| `20261105_register8_sv` | **scoreboard** | DUT 를 **모사** (`expected_q = tr.d`) — 정방향 |
| `20261111_uart_sv` | **monitor** | DUT 의 **역함수** (직렬→병렬) — 역방향 |

- DUT 가 **형태**를 바꾸면 (직렬화 · 인코딩 · 압축) → **monitor 가 역변환**
- DUT 가 형태는 유지하고 **타이밍**만 바꾸면 (레지스터 · 파이프라인) → **scoreboard 가 지연 모델**

둘 다 "비교 가능한 형태로 만드는 일" 이고 **어디서 하느냐**만 다르다.

---

## C. 문답 — task 시그니처는 약속이다

### 질문 (11/13 에 스스로 적어둔 것)

`uart_receive` 에 `receive_data` 를 인자로 꼭 넘겨야 하나? 그냥 `tr_out.tx_data` 를
직접 쓰면 안 되나?

### 내 답

기능적으로 깨지는 것은 없다. 더 나은 설계는 모르겠다.

### 앞부분은 맞다

`tr_out` 은 monitor 의 멤버이고 호출 시점에 이미 `new` 돼 있으므로 직접 써도 동작한다.
(이미 `tr_out.start_bit_error` 를 쓰고 있으니 그 전제는 어차피 깔려 있다)

### 문제는 수업 판의 **일관성**이다

```systemverilog
task uart_receive(output logic [7:0] receive_data);
    tr_out.start_bit_error = 0;      // 직접
    receive_data[i] = uart_vif.tx;   // 인자
    tr_out.stop_bit_error  = 1;      // 직접
    tr_out.frame_time_error = 0;     // 직접
endtask
```

**`tr_out` 의 필드 4개를 채우는데 그중 1개만 시그니처에 드러나 있다.**

#### 이게 만드는 버그

```systemverilog
tr_out = new;
uart_receive(tr_out.tx_data);     // 이 줄만 보면 tx_data 만 건드리는 것처럼 보인다
tr_out.stop_bit_error = 0;        // "초기화해두자"
```

세 번째 줄이 **task 가 계산한 값을 조용히 덮는다.** 에러도 경고도 안 난다.

**함수 시그니처는 "내가 무엇을 바꾸는지" 에 대한 약속이다.** 지키지 않으면 호출하는 쪽이
코드를 열어봐야만 안전하게 쓸 수 있고, 그러면 시그니처가 있을 이유가 없다.

| | 약속을 지키나 |
|---|---|
| 전부 직접 쓰기 | **지킴** — 인자가 없으니 거짓말할 게 없다. 대신 열어봐야 앎 |
| 전부 인자로 받기 | **지킴** — 무엇을 채우는지 드러남 |
| 수업 판 (섞여 있음) | **안 지킴** — 1개만 보이고 3개가 숨어 있음 |

**어느 쪽으로든 통일하면 되고, 통일 안 한 게 문제다.** 둘 중에는 인자로 받는 쪽이 낫다 —
task 가 `tr_out` 이라는 특정 멤버에 묶이지 않아 프레임을 두 개 동시에 받거나 다른 클래스에서
쓸 때 그대로 재사용된다.

### 자작 판은 이걸 이미 지키고 있었다

```systemverilog
fork
    uart_receive(tr_out.tx_data);
    start_bit_time_check(tr_out.start_bit_time);
join
```

두 task 모두 **인자로만** 결과를 내보낸다. `tr_out` 을 안에서 건드리지 않는다.
다만 A 에 적었듯 **검사 항목이 적어서 섞일 게 없었을 가능성**이 있으므로,
stop bit / frame time 검사를 추가할 때 이 구조가 유지되는지가 실제 시험이다.

---

## 고칠 습관

1. **task 를 쓸 때 "이 task 가 바꾸는 것" 을 전부 시그니처에 드러낸다.**
   인자 일부만 내놓고 나머지를 멤버로 쓰는 게 가장 나쁘다 — 없는 것보다 거짓 정보가 해롭다
2. **비교할 두 값을 먼저 정하고, 그 다음에 어디서 형태를 맞출지 정한다.**
   monitor 에서 역변환할지 scoreboard 에서 모사할지는 그 다음 문제다
3. **"더 간단한 코드" 와 "더 적게 검사하는 코드" 를 구분한다.**
   자작 판이 짧은 이유의 일부는 설계가 아니라 누락이었다

---

## 남은 것

- [ ] 두 판의 샘플링 시점을 파형으로 비교 (A 참고)
- [ ] 자작 판에 stop bit / frame time 검사를 추가했을 때 task 분리가 유지되는지
- [ ] 파형·콘솔 캡처를 `docs/` 에 추가

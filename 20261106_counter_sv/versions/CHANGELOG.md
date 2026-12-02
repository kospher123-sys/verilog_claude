# CHANGELOG — counter_256 class TB

`tb_counter256_sv_v1_problem.sv` 는 설계 기획만 보고 **혼자 짠 버전**, `tb_counter256_sv_v2_fixed.sv` 는 **수업 코드를 따라 짠 버전**입니다.
버그 수정 이력이 아니라, 두 코드를 비교해 **내가 잘못 알고 있던 개념과 고칠 코딩 습관**을 정리한 기록입니다.

## 변경점 요약 (v1 → v2)

| # | 위치 | v1 (자작) | v2 (수업) | 주제 |
|---|---|---|---|---|
| 1 | `transaction` | `bit rst;` | `rand bit rst;` | B |
| 2 | `environment.new()` | mailbox 생성 없음 | `mon2scb_mbox = new; gen2drv_mbox = new;` | A |
| 3 | `driver.run()` | `get()` 없음 | `gen2drv_mbox.get(tr);` 추가 | A |
| 4 | `monitor.run()` | `if (cnt_ifv.clk)` | `@(posedge clk); #1;` | C |
| 5 | `generator.run()` | `@(gen_next_evt); #1;` | `#1;` 삭제 | C |
| 6 | `monitor` / `scoreboard` | `scb_next_evt` 이벤트 사용 | 이벤트 제거, `mbox.get()` 블로킹만 사용 | C |

---

## A. 객체 생성과 데이터 흐름 (변경점 2 · 3) — 2026-12-02

**질문**
`environment` 에 `mailbox #(transaction) gen2drv_mbox;` 라고 선언만 하고 `= new;` 를 안 하면,
그 핸들에 `.put()` / `.get()` 을 호출했을 때 무슨 일이 벌어지는가?
그리고 v1 의 `driver.run()` 은 `gen2drv_mbox.get(tr)` 없이 `cnt_ifv.rst = tr.rst;` 를 실행하는데,
이때 `tr` 은 어떤 상태인가?

**내 답**
1. 선언하지 않은 핸들 호출 에러가 발생한다. 아마 컴파일 단계에서 실패.
2. `tr` 은 핸들만 가지고 객체를 갖지 못한 상태다. 호출해도 null 이 나오지 않을까.

**맞은 지점 (2번)**
v1 의 driver 는 `tr = new` 도, `mbox.get(tr)` 도 하지 않는다. 따라서 `tr` 은 null 핸들이고
`cnt_ifv.rst = tr.rst;` 는 null 객체의 멤버에 접근하는 것이 된다.

**틀린 지점 (1번의 "컴파일 단계")**
- `mailbox #(transaction) gen2drv_mbox;` 는 **문법적으로 완결된 선언문**이다. 컴파일(xvlog)·elaborate(xelab) 모두 통과한다.
  빠진 것은 선언이 아니라 **생성(`new`)** 이다.
- class·mailbox 타입 변수의 초기값은 `null` 이고, null 핸들에 메서드를 호출하면 **런타임 fatal error** 가 난다
  (xsim 메시지: null object access). 컴파일러는 그 핸들이 런타임에 무엇을 가리킬지 알 수 없어 잡아주지 못한다.
- 즉 v1 은 **빌드는 성공하고, 시뮬레이션이 시작된 직후 죽는다.** "컴파일 실패"와는 증상이 완전히 다르다.
- 2번과 3번 중 어느 쪽이 먼저 터지는지는 프로세스 실행 순서에 달려 있어 코드만으로는 단정할 수 없다
  (generator 의 `gen2drv_mbox.put(tr)` 도 null mailbox 접근이다).

**잘못 알고 있던 개념**
- **선언(declaration)과 생성(construction)을 하나로 묶어 생각했다.** SV 의 class 타입 변수는 선언해도 객체가 없는 null 핸들이며, `new` 가 별도로 필요하다.
- **null 접근을 컴파일 에러로 분류했다.** 핸들의 실제 대상은 런타임에 결정되므로, 이 종류의 실수는 컴파일러가 아니라 시뮬레이터가 잡는다.
- 3번은 2번과 별개의 문제다. mailbox 를 제대로 생성했더라도, driver 가 `get()` 을 하지 않으면 **generator → driver 데이터 흐름 자체가 끊긴다.** 받는 쪽이 없으면 put 한 transaction 은 큐에 쌓이기만 한다.

**고칠 코딩 습관**
- environment 처럼 하위 객체를 품는 클래스의 `new()` 에서는 **mailbox · event · 하위 클래스를 전부 생성했는지** 선언부와 나란히 두고 확인한다.
- 각 컴포넌트의 `run()` 을 쓸 때 **"무엇을 받고(get) 무엇을 내보내는가(put)"** 를 먼저 적고 나서 본문을 쓴다. v1 의 driver 는 받는 단계가 아예 비어 있었다.

---

## B. randomize() 와 rand 선언 (변경점 1) — 2026-12-02

**질문**
v1 처럼 `rand` 없이 선언한 상태에서 `tr.randomize()` 를 호출하면
(1) `rst` 에는 무슨 값이 들어가는가 (2) `randomize()` 자체는 성공하는가 실패하는가
(3) `counter` 는 v2 에서도 `rand` 가 안 붙어 있는데, 왜 `rst` 만 `rand` 가 필요했는가?

**내 답**
1. `rand` 키워드가 없어 초기값을 가지고 있다. 여기서는 x.
2. 성공할 것 같다. `rand` 로 선언된 변수에 랜덤값을 할당하는 메서드이므로, `rand` 가 없으면 값이 안 바뀔 뿐 에러는 안 난다.
3. DUT 에 자극을 주기 위한 값을 만드는 구조이기 때문이다. `counter` 는 DUT 의 출력이라 필요 없다.

**맞은 지점 (2 · 3번)**
- `randomize()` 는 **성공(1 반환)** 한다. 랜덤화할 `rand` 멤버가 없고 깨질 제약도 없으므로 할 일이 없는 것이고, 에러도 경고도 없다.
- `rand` 는 **TB 가 만들어서 DUT 에 넣는 자극(stimulus)** 필드에만 붙인다. `counter` 는 DUT 가 만들고 monitor 가 샘플링하는 **관측값**이므로 `rand` 대상이 아니다. 같은 `transaction` 클래스 안에 들어 있어도 역할이 정반대다.

**틀린 지점 (1번의 "x")**
- `bit` 은 **2-state 타입**이라 초기값이 **`0`** 이다. `x` 를 가질 수 없다.
- `x` 가 초기값인 것은 `logic` · `reg` 같은 **4-state 타입**이다. 같은 클래스 안의 `logic [7:0] counter;` 가 그쪽이다.
- 즉 v1 의 `rst` 는 **시뮬레이션 내내 0 에 고정**된다.

**이 둘이 합쳐지면 — 조용히 통과하는 TB**
- `bit` → 0 고정 + `randomize()` 조용히 성공 = **에러도 경고도 없이 돌아가고, reset 자극이 한 번도 들어가지 않는다.**
- 만약 초기값이 `x` 였다면 파형에 x 가 전파되어 **눈에 보였을 것**이다. `0` 은 "정상적인 값"처럼 보이기 때문에 더 위험하다.
- 이 종류의 실수가 최악인 이유: 컴파일 통과 → 시뮬레이션 완주 → PASS 출력. **버그가 없는 게 아니라 검증이 없는 상태**인데 화면상으로는 구별되지 않는다.

**잘못 알고 있던 개념**
- `bit` 과 `logic` 의 초기값을 같다고 생각했다. 2-state(`bit`, `byte`, `int`) 는 0, 4-state(`logic`, `reg`, `integer`) 는 x.
- `rand` 누락을 "값이 안 바뀌는" 정도의 문제로 봤는데, 실제로는 **검증 자체가 사라지는** 문제다.

**고칠 코딩 습관**
- `transaction` 클래스를 쓸 때 멤버마다 **"내가 만드는 값인가, DUT 가 만드는 값인가"** 를 먼저 구분하고, 전자에만 `rand` 를 붙인다.
- `randomize()` 의 반환값을 버리지 않는다: `if (!tr.randomize()) $fatal("randomize failed");` 제약을 쓰기 시작하면 실패가 조용히 묻히는 걸 막아 준다.
- 자극 신호가 실제로 변하고 있는지 **파형에서 먼저 확인**한 뒤 scoreboard 결과를 믿는다.

---

## 추가 발견 — scoreboard 판정이 공허하다 (v1 · v2 양쪽)

`counter_256` DUT 의 포트는 `clk, rst, mode, run_stop, clear, counter` 인데,
`counter_interface` 에는 `rst` 와 `counter` 밖에 없고 top module 의 DUT 인스턴스도 세 포트를 연결하지 않는다:

```systemverilog
counter_256 DUT (
    .clk    (clk),
    .rst    (countr_if.rst),
    .counter(countr_if.counter)
);   // mode, run_stop, clear 미연결
```

미연결 입력 포트는 `z` 이므로 DUT 의 `else if (run_stop)` 은 항상 거짓이고,
`counter` 는 preset 의 `rst=1` 로 0 이 된 뒤 **영원히 0 이다.**
그런데 scoreboard 는 `if (tr.counter == 0) PASS` 로 판정한다 — **무조건 PASS 다.**

이것은 v2 에서도 고쳐지지 않았다. A · B 를 전부 바로잡아도 이 TB 는 카운터의 증가 · 감소 · clear 동작을 검증하지 못한다.
`counter_interface` 에 `mode` · `run_stop` · `clear` 를 추가하고 driver 가 그 신호도 구동해야 한다.

---

## C. 시간 제어 — `#1`, `if(clk)`, event 제거 (변경점 4 · 5 · 6)

<!-- 진행 예정 -->

---

## 종합 — 반복해서 틀리는 패턴

<!-- A · B · C 를 다 정리한 뒤 작성 -->

---

## 그 외 파일

- `tb_counter_3mod_v1_wip.sv` — 3 mode TB 작성 중간본
- `counter_256_3mod_v1.sv` — 3 mode RTL 초안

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

## B. randomize() 와 rand 선언 (변경점 1)

<!-- 진행 예정 -->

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

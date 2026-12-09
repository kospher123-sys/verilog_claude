# sw — CPU 에서 돌리는 C 프로그램

RISC-V 컴파일러로 빌드해 `rtl/rv32i_instr.rom` 으로 만든 뒤
`instruction_mem.sv` 가 `$readmemh` 로 읽는다.

| 파일 | 내용 | 상태 |
|---|---|---|
| `ex1_assign.c` | 대입문 하나 | 확인 |
| `ex2_while.c` | `while` 루프 | **현재 `.rom` 이 이것** |
| `ex3_call.c` | 함수 호출 (`adder`) | 미실행 |

## 흐름

```
main.c  ──컴파일러──→  main.s  ──어셈블러──→  main.o
        ──링커──→  main.elf  ──objcopy──→  rv32i_instr.rom
        ──$readmemh──→  instr_rom[0:63]
```

**경계는 `rv32i_instr.rom` 한 파일이다.** 그 위쪽은 소프트웨어 도구,
아래쪽은 이 레포의 Verilog 설계다.

## 빌드 환경

로컬 툴체인 대신 **Compiler Explorer** 를 썼다.

| | |
|---|---|
| 사이트 | <https://godbolt.org/> |
| 컴파일러 | **RISC-V (32-bits) gcc 16.2.0** |
| 최적화 | **`-O0`** |

`-O0` 이라 **지역 변수가 전부 스택에 올라간다.** `a = a + 1` 이
`lw` → `addi` → `sw` 세 명령이 되는 이유다.
`-O2` 로 바꾸면 `a` 가 레지스터에만 머물러 `lw`/`sw` 가 사라지고 루프가 통째로
사라질 수도 있다 — **어떤 옵션으로 만든 `.rom` 인지가 재현에 필요하다.**

## 스택 포인터는 직접 넣었다

컴파일러 출력은 `addi sp, sp, -32` 부터 시작한다. **`sp` 에 처음 값을 넣는 명령이 없다.**

```
addi sp, zero, 256      <- 손으로 추가한 줄 (rv32i_instr.rom 의 첫 줄)
addi sp, sp, -32        <- 여기부터가 컴파일러 출력
sw   ra, 28(sp)
...
```

보통은 **부팅 코드(crt0)나 링커 스크립트**가 `sp` 를 세팅해준다.
이 CPU 에는 OS 도 부트로더도 없으므로 **누군가 직접 넣어야 한다.**

> 256 을 넣지 않으면 `sp` 가 `x` 인 채로 `addi sp, sp, -32` 가 실행되고,
> 그 뒤 모든 `sw`/`lw` 의 주소가 `x` 가 된다.

## 디스어셈블

`ex2_while.c` 의 결과는 [`../versions/CHANGELOG.md`](../versions/CHANGELOG.md) K-3 에 있다.

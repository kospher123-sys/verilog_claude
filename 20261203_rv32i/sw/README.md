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

## 빌드 명령

<!-- TODO: C -> rv32i_instr.rom 빌드 명령 기록 (컴파일러 이름·옵션, objcopy 옵션) -->

```
(미기록)
```

> 최적화 옵션에 따라 결과가 크게 달라진다. `-O0` 은 지역 변수를 전부 스택에 두고,
> `-O2` 는 레지스터에만 두어 `lw`/`sw` 가 사라진다.
> **어떤 옵션으로 만든 `.rom` 인지가 기록돼야 재현된다.**

## 디스어셈블

`ex2_while.c` 의 결과는 [`../versions/CHANGELOG.md`](../versions/CHANGELOG.md) K-3 에 있다.

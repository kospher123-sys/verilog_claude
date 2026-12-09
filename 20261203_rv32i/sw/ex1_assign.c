// 예제 1 — 대입문 하나
// 확인하는 것: int a = 0; a = a + 1; 이 lw -> addi -> sw 세 명령이 되는 것
//              (Load-Store 아키텍처 — 메모리를 직접 더하는 명령이 없다)

void main(void) {
    int a = 0;
    a = a + 1;
}

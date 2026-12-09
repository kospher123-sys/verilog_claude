// 예제 2 — while 루프   ★ 현재 rv32i_instr.rom 이 이 코드의 컴파일 결과다
// 확인하는 것: 조건 검사가 본문 뒤에 배치되고 처음에 jal 로 건너뛰는 것
//              파형의 pc 행에 28~48 루프가 10회 반복된다

void main(void) {
    int a = 0;
    while (a < 10) {
        a = a + 1;
    }
}

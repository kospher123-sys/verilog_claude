// 예제 3 — 함수 호출   (아직 실행하지 않음)
// 확인할 것: main 이 adder 를 부르면 jal 이 ra 를 덮어쓰므로
//            sw ra, 28(sp) 가 실제로 필요해진다.
//            파형에서 ra 가 두 번 바뀐다 (저장 -> jal 이 덮음 -> 복원)

int adder(int a, int b);

void main(void) {
    int a = 0;
    int sum = 0;
    while (a < 10) {
        a = a + 1;
        sum = adder(a, sum);
    }
}

int adder(int a, int b) {
    return a + b;
}

/* ============================================================
 *  FND 동작 파형 확인용 펌웨어
 *
 *  ODR[0] : 카운터
 *  ODR[1] : "Abcd"
 *  ODR[2] : "A 12"  (공백 포함)
 *
 *  시나리오
 *   1) 카운터 6 -> 15 (10 카운트), 한 스캔바퀴마다 +1
 *   2) 세트 1로 전환, "Abcd" 10 바퀴
 *   3) 세트 2로 전환, "A 12" 10 바퀴
 *   4) 세트 0(카운터)로 복귀 후 DP 동작
 *        - 네 자리 DP 전체가 3번 깜빡 (하드웨어 blink)
 *        - 왼쪽부터 누적 점등  : _ _ _ 1 ... 1 1 1 1
 *        - 왼쪽부터 누적 소등  : 1 1 1 1 ... _ _ _ _
 *
 *  ※ fnd_timebase 를 시뮬용으로 줄여야 한다 (SCAN_DIV 50, BLINK_DIV 8)
 * ============================================================ */

#define __IO volatile

typedef struct {
    __IO unsigned int DDR;      /* +0x00 */
    __IO unsigned int ODR[4];   /* +0x04 ~ +0x10 */
} FND_typedef;

typedef struct {
    __IO unsigned int DDR;
    __IO unsigned int ODR;
} GPO_typedef;

#define FND  ((FND_typedef *)0x20003000u)
#define GPO  ((GPO_typedef *)0x20000000u)

/* DDR 비트 필드 */
#define SET(n)      ((unsigned int)(n) & 0x3u)   /* [1:0]  세트 선택   */
#define DP(mask)    (((unsigned int)(mask) & 0xFu) << 2)
                                                 /* [5:2]  DP 자리     */
                                                 /*        bit0 = AN0(오른쪽) */
                                                 /*        bit3 = AN3(왼쪽)   */
#define DP_BLINK    (1u << 6)                    /* [6]    DP 점멸     */
#define DISP_OFF    (1u << 31)                   /* [31]   전체 소등   */

/* 파형 구간 마커. GPO->ODR 에 단계 번호를 쓴다. */
#define MARK(n)     (GPO->ODR = (unsigned int)(n))

/* --- 지연 ---------------------------------------------------
 * 실측 기준 (제어부 FSM: 일반 3클럭 / sw 6클럭 / lw 7클럭)
 * 루프 1회 = DLY_CYC 클럭. 아래 값은 빌드 후 디스어셈블로 확인함.
 *
 * SCAN_DIV = 50 이면 자리 하나 500 ns, 4자리 한 바퀴 2 us = 200 클럭
 * BLINK_DIV = 8 이면 blink 한 주기 8 us = 800 클럭
 */
#define DLY_CYC     26u                  /* 루프 1회 클럭 수        */
#define SCANS(n)    (((n) * 210u) / DLY_CYC)   /* n 스캔바퀴 만큼   */
#define BLINKS(n)   (((n) * 830u) / DLY_CYC)   /* n blink주기 만큼  */

static void delay_loop(unsigned int n)
{
    __IO unsigned int i;
    for (i = 0u; i < n; i++) { }
}

/* --- 정수 -> 4자리 ASCII (앞자리 소등) -----------------------
 * RV32I 에 나눗셈 명령이 없어 반복 뺄셈으로 자릿수를 뽑는다.
 * 상위 자리가 전부 0이면 0x00 을 넣어 그 자리를 소등시킨다.
 */
/* 컴파일러가 반복 뺄셈을 다시 나눗셈(__udivsi3)으로 되돌리는 걸 막는다.
 * 코드는 한 줄도 생성되지 않는다. RV32I 에는 나눗셈 명령이 없으므로
 * 이게 없으면 링크 단계에서 undefined reference 가 난다. */
#define KEEP_LOOP(a, b)  __asm__ volatile("" : "+r"(a), "+r"(b))

static unsigned int int2ascii(unsigned int data)
{
    unsigned int d, out = 0u, seen = 0u;

    if (data > 9999u) data = 9999u;

    d = 0u; while (data >= 1000u) { data -= 1000u; d++; KEEP_LOOP(data, d); }
    seen |= d;
    out = (out << 8) | (seen ? (unsigned char)(d + '0') : 0x00u);

    d = 0u; while (data >= 100u)  { data -= 100u;  d++; KEEP_LOOP(data, d); }
    seen |= d;
    out = (out << 8) | (seen ? (unsigned char)(d + '0') : 0x00u);

    d = 0u; while (data >= 10u)   { data -= 10u;   d++; KEEP_LOOP(data, d); }
    seen |= d;
    out = (out << 8) | (seen ? (unsigned char)(d + '0') : 0x00u);

    out = (out << 8) | (unsigned char)(data + '0');
    return out;
}

int main(void)
{
    unsigned int i;

    GPO->DDR = 0xFFu;

    /* 세트 3개에 내용을 미리 채운다.
     * 폰트 테이블에 있는 글자만 쓴다 (A b C d E F H L P U - 공백 0-9). */
    MARK(0x01);
    FND->ODR[1] = 0x41624364u;   /* "Abcd" */
    FND->ODR[2] = 0x41203132u;   /* "A 12"  (0x20 = 공백, 맨 아래 c만 점등) */
    FND->ODR[0] = int2ascii(6u);
    FND->DDR    = SET(0);

    /* --- 1. 카운터 6 -> 15, 한 바퀴마다 +1 -------------------
     * 9 -> 10 에서 두 자리가 되므로 앞자리 소등이 풀리는 게 보인다. */
    MARK(0x02);
    for (i = 6u; i <= 15u; i++) {
        FND->ODR[0] = int2ascii(i);
        delay_loop(SCANS(1));
    }

    /* --- 2. "Abcd" 10 바퀴 ------------------------------------ */
    MARK(0x03);
    FND->DDR = SET(1);
    delay_loop(SCANS(10));

    /* --- 3. "Ab12" 10 바퀴 ------------------------------------ */
    MARK(0x04);
    FND->DDR = SET(2);
    delay_loop(SCANS(10));

    /* --- 4-1. 카운터 복귀 + DP 전체 3번 깜빡 -------------------
     * 하드웨어 blink. 반주기 = BLINK_DIV x SCAN_DIV. */
    MARK(0x05);
    FND->DDR = SET(0) | DP(0xF) | DP_BLINK;
    delay_loop(BLINKS(3));

    /* --- 4-2. 왼쪽부터 누적 점등 ------------------------------
     * 왼쪽 = AN3 = DP 마스크의 bit3. */
    MARK(0x06);
    FND->DDR = SET(0) | DP(0x8);   /* 1 _ _ _ */
    delay_loop(SCANS(1));
    FND->DDR = SET(0) | DP(0xC);   /* 1 1 _ _ */
    delay_loop(SCANS(1));
    FND->DDR = SET(0) | DP(0xE);   /* 1 1 1 _ */
    delay_loop(SCANS(1));
    FND->DDR = SET(0) | DP(0xF);   /* 1 1 1 1 */
    delay_loop(SCANS(1));

    /* --- 4-3. 왼쪽부터 누적 소등 ------------------------------ */
    MARK(0x07);
    FND->DDR = SET(0) | DP(0x7);   /* _ 1 1 1 */
    delay_loop(SCANS(1));
    FND->DDR = SET(0) | DP(0x3);   /* _ _ 1 1 */
    delay_loop(SCANS(1));
    FND->DDR = SET(0) | DP(0x1);   /* _ _ _ 1 */
    delay_loop(SCANS(1));
    FND->DDR = SET(0) | DP(0x0);   /* _ _ _ _ */
    delay_loop(SCANS(1));

    MARK(0xFF);                    /* 끝 마커 */
    for (;;) { }
}

/* ============================================================
 *  FND 동작 파형 확인용 펌웨어
 *
 *  ODR[0] : 카운터
 *  ODR[1] : "Abcd"
 *  ODR[2] : "A 12"  (공백 포함)
 *
 *  통합본(rv32i_top) 용. 구간 마커는 GPIO(0x2000_2000) ODR 로 보낸다.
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
    __IO unsigned int DDR;   
    __IO unsigned int ODR[4];
} FND_typedef;

typedef struct {
    __IO unsigned int DDR;   /* +0x00  1 = 출력 */
    __IO unsigned int IDR;   /* +0x04  입력 값 (읽기 전용) */
    __IO unsigned int ODR;   /* +0x08  출력 값 */
} GPIO_typedef;

#define FND  ((FND_typedef *)0x20003000u)
#define GPIO ((GPIO_typedef *)0x20002000u)

/* DDR 비트 필드 */
#define SET(n)      ((unsigned int)(n) & 0x3u)   /* [1:0]  세트 선택   */
#define DP(mask)    (((unsigned int)(mask) & 0xFu) << 2)    /* [5:2]  DP 자리     */
#define DP_BLINK    (1u << 6)                    /* [6]    DP 점멸     */


/* 파형 구간 마커. GPIO->ODR 에 단계 번호를 쓴다.
 * GPIO 출력은 [3:0] 4비트(LD8~11)뿐이라 마커는 0x1 ~ 0xF 범위.
 * GPIO 는 PSELx[3] 이라 파형에서 구간 경계가 PSEL 펄스로 바로 보인다. */
#define MARK(n)     (GPIO->ODR = (unsigned int)(n) & 0xFu)


/* --- 지연 ---------------------------------------------------
 * 실측 기준 (제어부 FSM: 일반 3클럭 / sw 6클럭 / lw 7클럭)
 * 루프 1회 = DLY_CYC 클럭. 아래 값은 빌드 후 디스어셈블로 확인함.
 *
 * SCAN_DIV = 50 이면 자리 하나 500 ns, 4자리 한 바퀴 2 us = 200 클럭
 * BLINK_DIV = 8 이면 blink 한 주기 8 us = 800 클럭
 */
#define DLY_CYC     6u                   /* 루프 1회 클럭 수        */
#define SCANS(n)    (((n) * 210u) / DLY_CYC)   /* n 스캔바퀴 만큼   */
#define BLINKS(n)   (((n) * 830u) / DLY_CYC)   /* n blink주기 만큼  */

#define KEEP_LOOP(a, b)  __asm__ volatile("" : "+r"(a), "+r"(b))

/* 레지스터만 쓰는 지연 루프.
 * volatile 지역변수를 쓰면 스택에 올라가 바퀴마다 APB 접근이 3회 생긴다.
 * 빈 인라인 asm 으로 값만 불투명하게 만들어 루프가 지워지는 것을 막는다. */
static void delay_loop(unsigned int n)
{
    unsigned int i = 0u, d = 0u;
    while (i < n) { i++; KEEP_LOOP(i, d); }
}

static unsigned int int2ascii(unsigned int data)
{
    unsigned int d, out = 0u, seen = 0u;

    if (data > 9999u) data = 9999u;

    d = 0u; 
    while (data >= 1000u) {
        data -= 1000u;
        d++; 
        KEEP_LOOP(data, d); 
    }
    seen |= d;
    out = (out << 8) | (seen ? (unsigned char)(d + '0') : 0x00u);

    d = 0u; 
    while (data >= 100u)  {
        data -= 100u;  
        d++; 
        KEEP_LOOP(data, d); 
    }
    seen |= d;
    out = (out << 8) | (seen ? (unsigned char)(d + '0') : 0x00u);

    d = 0u; 
    while (data >= 10u)   {
        data -= 10u;   
        d++; 
        KEEP_LOOP(data, d); 
    }
    seen |= d;
    out = (out << 8) | (seen ? (unsigned char)(d + '0') : 0x00u);

    out = (out << 8) | (unsigned char)(data + '0');
    return out;
}

int main(void)
{
    unsigned int i;

    GPIO->DDR = 0x0Fu;   /* [3:0] 출력(LD8~11), [7:4] 입력(SW8~11) */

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

    MARK(0x0F);                    /* 끝 마커 (4비트라 0xF) */
    for (;;) { }
}
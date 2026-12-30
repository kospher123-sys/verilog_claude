// memory map
//RAM : base address 0x1000_0000
//GPO : base address 0x2000_0000
//GPI : base address 0x2000_1000
//GPIO: base address 0x2000_2000
//FND : base address 0x2000_3000
//UART: base address 0x2000_4000

//GPIO pin : [3:0] LD8~11 (output), [7:4] SW8~11 (input)

//SYSTEM DEFINE
#define __IO          volatile
#define SYS_ERROR     (-1)
#define SYS_OK        (1)
#define FND_WR_OK     (1)
#define FND_SET_ERROR (-1)

typedef struct {
    __IO unsigned int DDR;
    __IO unsigned int ODR;
} GPO_typedef;
typedef struct {
    __IO unsigned int DDR;
    __IO unsigned int IDR;
} GPI_typedef;
typedef struct {
    __IO unsigned int DDR;  //offset address 00
    __IO unsigned int IDR;  //offset address 04
    __IO unsigned int ODR;  //offset address 08
} GPIO_typedef;
typedef struct {
    __IO unsigned int DDR;  // [1:0] set, [5:2] DP 위치, [6] DP blink, [31] disp off
    __IO unsigned int ODR[4];
} FND_typedef;
typedef struct {
    __IO unsigned int STS;  // 0x00 : [3]rx_full [2]rx_empty [1]tx_full [0]tx_empty
    __IO unsigned int TXD;  // 0x04 : write only (TX FIFO push)
    __IO unsigned int RXD;  // 0x08 : read only  (RX FIFO pop)
} UART_typedef;

#define GPO_BASE     (0x20000000u)
#define GPI_BASE     (0x20001000u)
#define GPIO_BASE    (0x20002000u)
#define FND_BASE     (0x20003000u)
#define UART_BASE    (0x20004000u)

#define GPOA         ((GPO_typedef *)  GPO_BASE)
#define GPIB         ((GPI_typedef *)  GPI_BASE)
#define GPIOA        ((GPIO_typedef *) GPIO_BASE)
#define FND          ((FND_typedef *)  FND_BASE)
#define UART0        ((UART_typedef *) UART_BASE)

// bit field
#define BIT0         (1u)
#define BIT1         (1u<<1)
#define BIT2         (1u<<2)
#define BIT3         (1u<<3)
#define BIT4         (1u<<4)
#define BIT5         (1u<<5)
#define BIT6         (1u<<6)
#define BIT7         (1u<<7)

#define TX_EMPTY     (1u << 0)
#define TX_FULL      (1u << 1)
#define RX_EMPTY     (1u << 2)
#define RX_FULL      (1u << 3)

// delay_ms 의 1ms 반복 횟수 (시뮬레이션 때는 -DDELAY_COUNT=2 처럼 줄여서 빌드)
#ifndef DELAY_COUNT
#define DELAY_COUNT  3447   // 1ms 보정값 : 42 + 29*N + 3 = 100,008 클럭 (FND 카운터 경로 기준)
#endif

// APP mode (SW1:0 = GPI[1:0] 로 선택)
#define APP_LED_BLINK     (0u)
#define APP_FND_COUNTER   (1u)
#define APP_UART_ECHO     (2u)
#define APP_UART_TO_FND   (3u)

// 무딜레이 메인 루프 주기 기준 (시뮬레이션 때는 -DLOOP_HALF_SEC=100 처럼 줄여서 빌드)
#ifndef LOOP_HALF_SEC
#define LOOP_HALF_SEC 250000u
#endif

#define GPIO_LED     (BIT3 | BIT2 | BIT1 | BIT0)    // 0x0f : output
#define GPIO_SW      (BIT7 | BIT6 | BIT5 | BIT4)    // 0xf0 : input

void delay_ms(int ms);
int GPO_init(GPO_typedef *gpo, unsigned int control);
int GPI_init(GPI_typedef *gpi, unsigned int control);
int FND_init(FND_typedef *fnd, unsigned int control);
int GPIO_init(GPIO_typedef *gpio, unsigned int control);
int sys_init(void);

void GPO_write(GPO_typedef *gpo, unsigned int wdata);
unsigned int GPI_read(GPI_typedef *gpi);
void GPIO_write(GPIO_typedef *gpio, unsigned int wdata);
unsigned int GPIO_read(GPIO_typedef *gpio);
void app_gpio_sw_led(void);
void app_led_blink(unsigned int delay);
int FND_write(FND_typedef *fnd, unsigned int set, unsigned int wdata);
void FND_setting(FND_typedef *fnd, unsigned int control);
unsigned int int2ascii(unsigned int data);
unsigned int char2ascii(unsigned char *c_data);
void UART_putc(UART_typedef *uart, unsigned char c);
void UART_puts(UART_typedef *uart, const char *str);
int UART_getc_nb(UART_typedef *uart, unsigned char *ch);
void app_uart_echo(void);
void app_uart_to_fnd(unsigned int *fnd_buf);

int main(void) {
    int ret = SYS_ERROR;
    int tick_count = 0;
    unsigned int app_sel = APP_LED_BLINK;
    unsigned int loop_cnt = 0;
    unsigned int led_on = 0;
    unsigned int fnd_buf = 0;

    ret = sys_init();
    if(ret != SYS_OK) {
        return SYS_ERROR;
    }

    // uart boot message (전원/리셋 시 1회 송신)
    // 문자열 상수는 ROM 에 들어가서 CPU 가 load 로 못 읽음 -> 한 글자씩 송신
    UART_putc(UART0, 'O');
    UART_putc(UART0, 'K');
    UART_putc(UART0, '\r');
    UART_putc(UART0, '\n');

    // gpo ddr : 0xa5 write
    GPO_write(GPOA, 0xa5);
    delay_ms(1000);
    GPO_write(GPOA, 0x00);
    FND_write(FND, 0, int2ascii(0));

    // 스위치(SW1:0)로 동작 모드 선택 (무딜레이 논블로킹 루프)
    while(1){
        // SW1:0 (GPI[1:0]) 로 앱 모드 선택 (00:LED, 01:FND, 10:UART Echo, 11:UART->FND)
        app_sel = GPI_read(GPIB) & 0x3u;

        // gpio : sw [7:4] -> led [3:0] (LED blink 모드에서는 GPIO LED 를 blink 가 사용)
        if (app_sel != APP_LED_BLINK) {
            app_gpio_sw_led();
        }

        switch (app_sel) {
            case APP_LED_BLINK:
                if (++loop_cnt >= LOOP_HALF_SEC) {
                    loop_cnt = 0;
                    led_on ^= 1u;
                    // GPIO 로 blink : 켤 때 SW8~11(GPIO[7:4]) 값 -> LD8~11(GPIO[3:0]), 끌 때 0
                    GPIO_write(GPIOA, led_on ? ((GPIO_read(GPIOA) & GPIO_SW) >> 4) : 0x00u);
                }
                break;

            case APP_FND_COUNTER:
                tick_count++;
                if (tick_count == 10000) {
                    tick_count = 0;
                }
                FND_write(FND, 0, int2ascii(tick_count));
                // 1초 대기 : 100ms x 10회. 그 사이에도 모드 전환과 GPIO 미러링을 유지한다
                for (loop_cnt = 0; loop_cnt < 10u; loop_cnt++) {
                    if ((GPI_read(GPIB) & 0x3u) != APP_FND_COUNTER) break;
                    app_gpio_sw_led();
                    delay_ms(100);
                }
                break;

            case APP_UART_ECHO:
                app_uart_echo();
                break;

            case APP_UART_TO_FND:
                app_uart_to_fnd(&fnd_buf);
                break;

            default:
                break;
        }
    }
    return 0;
}

void app_led_blink(unsigned int delay){
    GPO_write(GPOA,GPI_read(GPIB));
    delay_ms(delay);
    GPO_write(GPOA,0x00);
    delay_ms(delay);
}


int GPO_init(GPO_typedef *gpo, unsigned int control){
    int ret = SYS_ERROR;
    ret = gpo->DDR;
    if(ret != 0x00){   //칩초기화가 정상적인지 확인하는 로직
        return SYS_ERROR;
    }
    gpo->DDR = control;
    return  SYS_OK;
}

int GPI_init(GPI_typedef *gpi, unsigned int control){
    int ret = SYS_ERROR;
    ret = gpi -> DDR;
    if(ret != 0x00){
        return SYS_ERROR;
    }
    gpi->DDR = control;
    return SYS_OK;
}

// IO, peripahral system init function
int sys_init(void) {
    int GPO_ret = SYS_ERROR;
    int GPI_ret = SYS_ERROR;
    int FND_ret = SYS_ERROR;
    int GPIO_ret = SYS_ERROR;

    GPO_ret = GPO_init(GPOA,0xff);
    GPI_ret = GPI_init(GPIB,0xff);
    FND_ret = FND_init(FND,0x00000000);
    GPIO_ret = GPIO_init(GPIOA, GPIO_LED);   // ddr : 0x0f
    if(GPO_ret != SYS_OK) return GPO_ret;
    if(GPI_ret != SYS_OK) return GPI_ret;
    if(FND_ret != SYS_OK) return FND_ret;
    if(GPIO_ret != SYS_OK) return GPIO_ret;

    return SYS_OK;
}

void delay_ms(int ms) {
    // 곱셈 없이 이중 반복문 (rv32i 에는 mul 명령이 없음)
    for (__IO int i = 0; i < ms; i++) {
        for (__IO int j = 0; j < DELAY_COUNT; j++);
    }
}
//GPO write
void GPO_write(GPO_typedef *gpo, unsigned int wdata) {
    gpo->ODR = wdata;
}

unsigned int GPI_read(GPI_typedef *gpi){
    return gpi->IDR;
}

// uart echo : RX FIFO 에 쌓인 글자를 모두 그대로 송신
void app_uart_echo(void){
    unsigned char ch = 0;
    while (UART_getc_nb(UART0, &ch)) {
        UART_putc(UART0, ch);
    }
}

// uart -> fnd : 수신 즉시 에코 + 출력 가능 문자를 FND 4자리에 시프트 표시 (CR/LF 무시)
void app_uart_to_fnd(unsigned int *fnd_buf){
    unsigned char ch = 0;
    while (UART_getc_nb(UART0, &ch)) {
        UART_putc(UART0, ch);
        if (ch >= 0x20u && ch <= 0x7Eu) {
            *fnd_buf = (*fnd_buf << 8) | (unsigned int)ch;
            FND_write(FND, 0, *fnd_buf);
        }
    }
}

// sw [7:4] -> led [3:0]
void app_gpio_sw_led(void){
    unsigned int read_sw = 0;

    read_sw = GPIO_read(GPIOA);
    read_sw = (read_sw & GPIO_SW) >> 4;
    GPIO_write(GPIOA, read_sw);
}

// GPIO init : DDR set
int GPIO_init(GPIO_typedef *gpio, unsigned int control){
    int ret = SYS_ERROR;
    ret = gpio->DDR;
    if(ret != 0x00){
        return SYS_ERROR;
    }
    gpio->DDR = control;
    return SYS_OK;
}

// GPIO write : ODR
void GPIO_write(GPIO_typedef *gpio, unsigned int wdata) {
    gpio->ODR = wdata;
}

// GPIO read : IDR
unsigned int GPIO_read(GPIO_typedef *gpio){
    return gpio->IDR;
}

int FND_init(FND_typedef *fnd, unsigned int control) {
    int ret = SYS_ERROR;
    ret = fnd -> DDR;
    if(ret != 0x00){
        return SYS_ERROR;
    }

    fnd->DDR = control; // 0x00000000 -> odr[0] display
    return SYS_OK;
}

int FND_write(FND_typedef *fnd, unsigned int set, unsigned int wdata){
    if(set >= 4) return FND_SET_ERROR;
    fnd->ODR[set] = wdata;
    return FND_WR_OK;
}

void FND_setting(FND_typedef *fnd, unsigned int control){
    fnd->DDR = control; // 0x00000000 -> odr[0] display
}

// 빼기 반복으로 자릿수 계산 (asm 줄은 컴파일러가 반복문을 나눗셈 함수로 바꾸지 못하게 막는 용도)
unsigned int int2ascii(unsigned int data){
    unsigned int d;
    unsigned int i_data =0, seen = 0;
    if (data > 9999) data = 9999;

    d = 0;
    while (data >= 1000) { data -= 1000; d++; __asm__ volatile ("" : "+r"(data)); }
    seen |= d;
    i_data = i_data << 8;
    i_data = i_data | (seen ? (unsigned char)(d + '0') : 0x00);

    d = 0;
    while (data >= 100) { data -= 100; d++; __asm__ volatile ("" : "+r"(data)); }
    seen |= d;
    i_data = i_data << 8;
    i_data = i_data | (seen ? (unsigned char)(d + '0') : 0x00);

    d = 0;
    while (data >= 10) { data -= 10; d++; __asm__ volatile ("" : "+r"(data)); }
    seen |= d;
    i_data = i_data << 8;
    i_data = i_data | (seen ? (unsigned char)(d + '0') : 0x00);

    i_data = i_data << 8;
    i_data = i_data | (unsigned char)(data + '0');

    return i_data;
}

unsigned int char2ascii(unsigned char *c_data){
    unsigned int i_data = 0;
    int i = 0;
    for (i=0; i<4 ; i++) {
        if(c_data[i] == 0x00) break;
        i_data = i_data<<8;
        i_data = i_data | (unsigned int)c_data[i];
    }

    return i_data;
}

// UART : 1 byte send (TX FIFO 가 꽉 차 있으면 기다림)
void UART_putc(UART_typedef *uart, unsigned char c) {
    while (uart->STS & TX_FULL);
    uart->TXD = c;
}

// UART : string send
void UART_puts(UART_typedef *uart, const char *str) {
    while (*str) {
        UART_putc(uart, *str++);
    }
}

// UART : 1 byte receive (non-blocking, 받은 글자 없으면 0)
int UART_getc_nb(UART_typedef *uart, unsigned char *ch) {
    if (uart->STS & RX_EMPTY) return 0;
    *ch = (unsigned char)uart->RXD;
    return 1;
}

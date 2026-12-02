# homework — 수업 제출 과제 발표자료

수업 중 제출한 과제 발표자료(PPT)를 **슬라이드 이미지로 변환**해 보관한 폴더입니다.

## 왜 이미지인가

- 원본 PPTX 18개 합계가 **약 449 MB** 입니다. GitHub 은 파일 하나당 100 MB 가 하드 제한이라 2개는 푸시 자체가 불가능합니다.
- 큰 파일의 대부분은 **PPT 에 박아 넣은 보드 동작 MP4 영상**이었습니다 (예: `STOP_WATCH_WATCH` 160 MB 중 149 MB).
- 슬라이드를 100 DPI JPEG 로 렌더링하면 전체가 **약 27 MB** 로 줄고, GitHub README 에서 **클릭 없이 바로 보입니다.** PPTX 는 다운로드만 됩니다.
- 이미지는 텍스트 검색이 되지 않으므로, 각 폴더에 슬라이드 텍스트를 `slides.txt` 로 함께 두었습니다.

원본 PPTX 와 영상은 레포에 넣지 않고 로컬에 보관합니다. 변환은 [`../tools/pptx_to_slides.py`](../tools/pptx_to_slides.py) 로 재현할 수 있습니다.

## 목록

총 18개 과제 · 슬라이드 334장 · 27.2 MB

| 과제 | 제목 | 슬라이드 | 관련 실습 | 매핑 | 영상 |
|---|---|---|---|---|---|
| [`HW01_8bit_adder`](HW01_8bit_adder/) | 8-bit Adder 설계 | 15장 | [`20261001_adder`](../20261001_adder/) | 확실 | - |
| [`HW01_adder_fnd`](HW01_adder_fnd/) | 8-bit Full Adder BCD 설계 및 FPGA 검증 | 19장 | [`20261002_adder_fnd`](../20261002_adder_fnd/) | 확실 | - |
| [`HW03_adder_fnd`](HW03_adder_fnd/) | 8-bit Full Adder BCD 설계 및 FPGA 검증 (확장) | 32장 | [`20261006_adder_fnd_counter`](../20261006_adder_fnd_counter/) | 추정 | - |
| [`HW03_counter`](HW03_counter/) | Counter 설계 및 FPGA 검증 | 23장 | [`20261007_counter_10000`](../20261007_counter_10000/) | 추정 | O |
| [`HW05_fsm`](HW05_fsm/) | LED_FSM 설계 및 FPGA 검증 | 25장 | [`20261008_control`](../20261008_control/) | 확실 | - |
| [`HW05_0101pattern_detect`](HW05_0101pattern_detect/) | 0101 Pattern Detect & BTN_DEBOUNCE 설계 | 16장 | [`20261012_scq_det_mealy`](../20261012_scq_det_mealy/) | 확실 | - |
| [`HW06_counter_10000_btn`](HW06_counter_10000_btn/) | Counter10000_btn 설계 | 15장 | [`20261012_counter_fsm`](../20261012_counter_fsm/) | 확실 | O |
| [`HW_extra_stopwatch_watch`](HW_extra_stopwatch_watch/) | STOP WATCH · WATCH | 19장 | [`20261014_stopwtch_watch`](../20261014_stopwtch_watch/) | 확실 | O |
| [`HW07_uart_loopback`](HW07_uart_loopback/) | UART_LOOPBACK 설계 | 20장 | [`20261015_uart`](../20261015_uart/) | 확실 | - |
| [`HW08_fifo`](HW08_fifo/) | FIFO 검증 | 9장 | [`20261021_RAM`](../20261021_RAM/) | 확실 | - |
| [`HW09_uart_loopback_fifo`](HW09_uart_loopback_fifo/) | FIFO + UART_LOOPBACK 설계 및 검증 | 25장 | [`20261027_UART_FIFO_ASCII`](../20261027_UART_FIFO_ASCII/) | 추정 | - |
| [`HW10_uart_fifo_ascii`](HW10_uart_fifo_ascii/) | UART_FIFO_ASCII 설계 및 검증 | 12장 | [`20261027_UART_FIFO_ASCII`](../20261027_UART_FIFO_ASCII/) | 확실 | - |
| [`HW12_fork_join`](HW12_fork_join/) | Fork-Join 사용예시 | 4장 | [`20261103_adder_sv`](../20261103_adder_sv/) | 확실 | - |
| [`HW11_environment_mailbox`](HW11_environment_mailbox/) | generator · interface · transaction · mailbox · environment 사용예시 | 24장 | [`20261105_register8_sv`](../20261105_register8_sv/) | 추정 | - |
| [`HW14_counter_256`](HW14_counter_256/) | COUNTER_256 (3-MODE) SystemVerilog TB 설계 및 검증 | 14장 | [`20261106_counter_sv`](../20261106_counter_sv/) | 확실 | - |
| [`HW15_ram_sv`](HW15_ram_sv/) | RAM TB 버전 1 vs 버전 2 — Scoreboard 기대값 비교 방식 | 12장 | [`20261109_sram_sv`](../20261109_sram_sv/) | 확실 | - |
| [`HW16_fifo_sv`](HW16_fifo_sv/) | FIFO SystemVerilog 검증 | 18장 | [`20261110_fifo_sv`](../20261110_fifo_sv/) | 확실 | - |
| [`HW_extra_uart_fifo_uvm`](HW_extra_uart_fifo_uvm/) | UART_LOOPBACK_FIFO UVM 기반 검증 (VCS) | 32장 | [`20261125_uvm`](../20261125_uvm/) | 추정 | - |

**매핑** 열이 `추정` 인 항목은 과제 번호와 실습 날짜 폴더의 대응을 슬라이드 제목·내용으로 추측한 것입니다. 틀렸으면 고쳐 주세요.

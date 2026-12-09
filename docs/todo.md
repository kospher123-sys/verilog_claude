# 남은 작업 (TODO)

각 README · CHANGELOG 의 `<!-- TODO -->` 를 모은 문서입니다. 빈 TODO 는 **바로 위 섹션 제목**으로 분류했습니다.
**이 파일을 직접 고치지 마세요** — `tools/gen_docs.py` 가 재생성합니다. 원래 파일의 TODO 를 채우면 여기서 사라집니다.

<sub>자동 생성 · 기준일 2026-12-09 · 64곳 / 10종류</sub>

## 종류별

### 배운 점 — 29곳

[`20260930_gates`](../20260930_gates/README.md) · [`20261001_adder`](../20261001_adder/README.md) · [`20261002_adder_fnd`](../20261002_adder_fnd/README.md) · [`20261006_adder_fnd_counter`](../20261006_adder_fnd_counter/README.md) · [`20261007_blk_nblk`](../20261007_blk_nblk/README.md) · [`20261007_counter_10000`](../20261007_counter_10000/README.md) · [`20261008_control`](../20261008_control/README.md) · [`20261012_counter_fsm`](../20261012_counter_fsm/README.md) · [`20261012_scq_det_mealy`](../20261012_scq_det_mealy/README.md) · [`20261013_fsm_counter_fnd`](../20261013_fsm_counter_fnd/README.md) · [`20261014_stopwtch_watch`](../20261014_stopwtch_watch/README.md) · [`20261015_uart`](../20261015_uart/README.md) · [`20261016_tb_top`](../20261016_tb_top/README.md) · [`20261021_RAM`](../20261021_RAM/README.md) · [`20261021_UART_ASCII_FND`](../20261021_UART_ASCII_FND/README.md) · [`20261021_uart_ascii_MASTER`](../20261021_uart_ascii_MASTER/README.md) · [`20261027_UART_FIFO_ASCII`](../20261027_UART_FIFO_ASCII/README.md) · [`20261028_sensor`](../20261028_sensor/README.md) · [`20261029_sensorproject`](../20261029_sensorproject/README.md) · [`20261030_PORJECT_SENSOT_UART`](../20261030_PORJECT_SENSOT_UART/README.md) · [`20261103_adder_sv`](../20261103_adder_sv/README.md) · [`20261105_register8_sv`](../20261105_register8_sv/README.md) · [`20261106_counter_sv`](../20261106_counter_sv/README.md) · [`20261109_sram_sv`](../20261109_sram_sv/README.md) · [`20261110_fifo_sv`](../20261110_fifo_sv/README.md) · [`20261118_textbook_sv`](../20261118_textbook_sv/README.md) · [`20261125_uvm`](../20261125_uvm/README.md) · [`20261201_dedicated_cpu`](../20261201_dedicated_cpu/README.md) · [`20261202_dedicated_cpu1`](../20261202_dedicated_cpu1/README.md)

### 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드 — 27곳

[`20260930_gates`](../20260930_gates/README.md) · [`20261001_adder`](../20261001_adder/README.md) · [`20261002_adder_fnd`](../20261002_adder_fnd/README.md) · [`20261006_adder_fnd_counter`](../20261006_adder_fnd_counter/README.md) · [`20261007_blk_nblk`](../20261007_blk_nblk/README.md) · [`20261007_counter_10000`](../20261007_counter_10000/README.md) · [`20261008_control`](../20261008_control/README.md) · [`20261012_counter_fsm`](../20261012_counter_fsm/README.md) · [`20261012_scq_det_mealy`](../20261012_scq_det_mealy/README.md) · [`20261013_fsm_counter_fnd`](../20261013_fsm_counter_fnd/README.md) · [`20261014_stopwtch_watch`](../20261014_stopwtch_watch/README.md) · [`20261015_uart`](../20261015_uart/README.md) · [`20261016_tb_top`](../20261016_tb_top/README.md) · [`20261021_RAM`](../20261021_RAM/README.md) · [`20261021_UART_ASCII_FND`](../20261021_UART_ASCII_FND/README.md) · [`20261021_uart_ascii_MASTER`](../20261021_uart_ascii_MASTER/README.md) · [`20261027_UART_FIFO_ASCII`](../20261027_UART_FIFO_ASCII/README.md) · [`20261028_sensor`](../20261028_sensor/README.md) · [`20261029_sensorproject`](../20261029_sensorproject/README.md) · [`20261030_PORJECT_SENSOT_UART`](../20261030_PORJECT_SENSOT_UART/README.md) · [`20261103_adder_sv`](../20261103_adder_sv/README.md) · [`20261105_register8_sv`](../20261105_register8_sv/README.md) · [`20261106_counter_sv`](../20261106_counter_sv/README.md) · [`20261109_sram_sv`](../20261109_sram_sv/README.md) · [`20261111_uart_sv`](../20261111_uart_sv/README.md) · [`20261118_textbook_sv`](../20261118_textbook_sv/README.md) · [`20261125_uvm`](../20261125_uvm/README.md)

## 개별 건

| 작업 | 위치 |
|---|---|
| ASM 차트 이미지를 docs/ 에 추가 (수업에서 TX 를 ASM 으로 설계한 것 — 2.2 절) | [`20261030_PORJECT_SENSOT_UART/README.md`](../20261030_PORJECT_SENSOT_UART/README.md) |
| 설계사양_검증계획.md 를 재배치 — 2장(관련 이론)을 뒤로 빼고 "설계 판단(선택지 → 고른 것 → 이유 → 대가)" 을 앞에 둔다 | [`20261030_PORJECT_SENSOT_UART/README.md`](../20261030_PORJECT_SENSOT_UART/README.md) |
| 이진 -> BCD 변환(Double Dabble) 학습 후 2장에 다시 추가. ascii_sender 의 CONVERT 단계가 쓰는 방식 | [`20261030_PORJECT_SENSOT_UART/README.md`](../20261030_PORJECT_SENSOT_UART/README.md) |
| Vivado 파형 캡처를 docs/ 에 넣고 아래처럼 임베드 | [`20261110_fifo_sv/README.md`](../20261110_fifo_sv/README.md) |
| Verdi 파형 캡처를 docs/ 에 추가 (state 전이 + areg_q/sumreg_q 누적) | [`20261201_dedicated_cpu/README.md`](../20261201_dedicated_cpu/README.md) |
| Verdi 파형 캡처 (register_file 의 ra0/ra1/wa 전환과 rd0/rd1) | [`20261202_dedicated_cpu1/README.md`](../20261202_dedicated_cpu1/README.md) |
| 고칠 코딩 습관 | [`20261202_dedicated_cpu1/versions/CHANGELOG.md`](../20261202_dedicated_cpu1/versions/CHANGELOG.md) |
| C -> rv32i_instr.rom 빌드 명령 기록 (컴파일러 이름·옵션, objcopy 옵션) | [`20261203_rv32i/sw/README.md`](../20261203_rv32i/sw/README.md) |

# 모듈 중복 맵

같은 이름의 모듈이 여러 프로젝트에 복사되어 있습니다. Vivado 프로젝트마다 소스를 복사해 쓴 결과이며,
**프로젝트별로 수정된 사본일 수 있으므로 의도적으로 유지**합니다. 어떤 프로젝트가 어떤 모듈을 썼는지 확인하는 용도입니다.

- **사본 수**: 날짜 폴더 전체에서 같은 파일명이 나타난 횟수 (`lib/`, `showcase/` 제외)
- **내용 변형**: 그중 내용이 서로 다른 버전의 개수 (1이면 전부 동일, 2 이상이면 프로젝트별로 수정됨)
- **lib/ 원본**: `lib/rtl/`에 임포트용 원본이 있는지

<sub>자동 생성: `tools/gen_module_map.py` · 기준일 2027-01-02</sub>

| 모듈 | 사본 수 | 내용 변형 | lib/ 원본 | 등장 프로젝트 |
|---|---|---|---|---|
| `fnd_controller.v` | 10 | 8 | O | 20261002_adder_fnd, 20261013_fsm_counter_fnd, 20261014_stopwtch_watch, 20261021_UART_ASCII_FND, 20261021_uart_ascii_MASTER, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject |
| `uart_rx.v` | 9 | 3 | - | 20261015_uart, 20261021_RAM, 20261021_UART_ASCII_FND, 20261021_uart_ascii_MASTER, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject, 20261030_PORJECT_SENSOT_UART, 20261125_uvm |
| `adder.v` | 8 | 4 | - | 20261001_adder, 20261002_adder_fnd, 20261006_adder_fnd_counter, 20261007_blk_nblk, 20261007_counter_10000, 20261008_control, 20261012_counter_fsm, 20261013_fsm_counter_fnd |
| `btn_debounce.v` | 8 | 4 | O | 20261012_counter_fsm, 20261013_fsm_counter_fnd, 20261014_stopwtch_watch, 20261015_uart, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject, 20261030_PORJECT_SENSOT_UART |
| `uart_datastate.v` | 8 | 4 | - | 20261015_uart, 20261021_RAM, 20261021_UART_ASCII_FND, 20261021_uart_ascii_MASTER, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject, 20261125_uvm |
| `uart.v` | 7 | 5 | - | 20261015_uart, 20261021_RAM, 20261021_UART_ASCII_FND, 20261021_uart_ascii_MASTER, 20261028_sensor, 20261030_PORJECT_SENSOT_UART, 20261125_uvm |
| `controll_unit_btn.v` | 6 | 3 | O | 20261012_counter_fsm, 20261013_fsm_counter_fnd, 20261014_stopwtch_watch, 20261016_tb_top, 20261027_UART_FIFO_ASCII, 20261029_sensorproject |
| `fifo.v` | 5 | 2 | - | 20261021_RAM, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject, 20261030_PORJECT_SENSOT_UART |
| `rv32i_control_unit.sv` | 5 | 4 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `rv32i_cpu.sv` | 5 | 4 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `rv32i_datapath.sv` | 5 | 4 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `rv32i_pkg.sv` | 5 | 4 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `stopwatch.v` | 5 | 4 | - | 20261014_stopwtch_watch, 20261016_tb_top, 20261027_UART_FIFO_ASCII, 20261029_sensorproject, 20261030_PORJECT_SENSOT_UART |
| `counter_10000.v` | 4 | 3 | - | 20261007_counter_10000, 20261008_control, 20261012_counter_fsm, 20261013_fsm_counter_fnd |
| `instruction_mem.sv` | 4 | 3 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb |
| `rv32i.sv` | 4 | 2 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb |
| `tb_rv32i.sv` | 4 | 4 | - | 20261203_rv32i, 20261216_rv32i_multi, 20261217_rv32i_m_apb, 20261222_rv32i_apb |
| `tb_tick_gen.v` | 4 | 4 | - | 20261015_uart, 20261021_RAM, 20261021_uart_ascii_MASTER, 20261027_UART_FIFO_ASCII |
| `uart_ascii_decorder.v` | 4 | 4 | - | 20261021_uart_ascii_MASTER, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject |
| `uart_loopback_FIFO.v` | 4 | 3 | - | 20261021_RAM, 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject |
| `UART_FIFO_ASCII.v` | 3 | 3 | - | 20261027_UART_FIFO_ASCII, 20261028_sensor, 20261029_sensorproject |
| `apb_data_mem.sv` | 3 | 2 | - | 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `apb_gpi.sv` | 3 | 3 | - | 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `apb_gpo.sv` | 3 | 2 | - | 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `apb_requester.sv` | 3 | 2 | - | 20261217_rv32i_m_apb, 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `controll_unit.v` | 3 | 2 | - | 20261012_counter_fsm, 20261012_scq_det_mealy, 20261013_fsm_counter_fnd |
| `counter_fsm.v` | 3 | 3 | - | 20261008_control, 20261012_counter_fsm, 20261012_scq_det_mealy |
| `tb_counter_10000.v` | 3 | 2 | - | 20261007_counter_10000, 20261013_fsm_counter_fnd, 20261014_stopwtch_watch |
| `tb_counter_4.v` | 3 | 2 | - | 20261002_adder_fnd, 20261006_adder_fnd_counter, 20261007_counter_10000 |
| `tb_fsm.v` | 3 | 1 | - | 20261008_control, 20261012_counter_fsm, 20261013_fsm_counter_fnd |
| `watch.v` | 3 | 2 | - | 20261014_stopwtch_watch, 20261027_UART_FIFO_ASCII, 20261029_sensorproject |
| `watch_stopwatch.v` | 3 | 2 | - | 20261014_stopwtch_watch, 20261027_UART_FIFO_ASCII, 20261029_sensorproject |
| `SR04_MASTER.v` | 2 | 2 | - | 20261028_sensor, 20261029_sensorproject |
| `apb_gpio.sv` | 2 | 2 | - | 20261222_rv32i_apb, 20261223_rv32i_apb_soc |
| `data_mem.sv` | 2 | 1 | - | 20261203_rv32i, 20261216_rv32i_multi |
| `dedicated_cpu1.sv` | 2 | 2 | - | 20261201_dedicated_cpu, 20261202_dedicated_cpu1 |
| `dht11_unit.v` | 2 | 2 | - | 20261028_sensor, 20261029_sensorproject |
| `tb_adder.v` | 2 | 2 | - | 20261001_adder, 20261007_blk_nblk |
| `tb_adder_fnd_800hz.v` | 2 | 2 | - | 20261002_adder_fnd, 20261006_adder_fnd_counter |
| `uart_tx.v` | 2 | 2 | - | 20261015_uart, 20261030_PORJECT_SENSOT_UART |
| `watch_counter_adder.v` | 2 | 1 | - | 20261014_stopwtch_watch, 20261027_UART_FIFO_ASCII |

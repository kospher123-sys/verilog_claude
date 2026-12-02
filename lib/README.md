# lib — 임포트용 원본 모듈

다른 Vivado 프로젝트에 "Add Sources → Copy sources into project"로 가져다 쓰는 원본 모듈입니다.
각 프로젝트 폴더 안의 사본은 **그 프로젝트에 맞게 수정된 것일 수 있으므로** 여기 파일로 덮어쓰지 마세요.

## rtl/

| 파일 | 역할 | 최초 작성 프로젝트 |
|---|---|---|
| `fnd_controller.v` | FND(7-segment) 4자리 시분할 출력 | 20261002_adder_fnd |
| `btn_debounce.v` | 버튼 디바운스 (shift register + 다수결) | 20261012_counter_fsm |
| `controll_unit_btn.v` | 버튼 입력 FSM 제어부 | 20261012_counter_fsm |

## constraints/

| 파일 | 역할 |
|---|---|
| `Basys-3-Master.xdc` | Basys-3 보드 핀 제약 (전체 핀 주석 포함 마스터 파일) |

사본이 어느 프로젝트에 몇 개 있고 내용이 몇 가지로 갈렸는지는 [`../docs/module_map.md`](../docs/module_map.md)에 정리돼 있습니다.

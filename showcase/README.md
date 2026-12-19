# showcase — 완성 프로젝트 스냅샷

날짜별 폴더에서 **완성된 프로젝트만 복제해 둔 읽기 전용 스냅샷**입니다.
강의 챕터가 끝나 다음 챕터로 넘어갈 때 수동으로 복제합니다.

## 규칙 (지키지 않으면 어느 쪽이 최신인지 알 수 없게 됩니다)

1. **수정은 항상 원본 날짜 폴더에서만** 합니다. showcase 안의 파일은 고치지 않습니다.
2. 원본이 바뀌면 showcase 폴더를 **지우고 다시 복제**합니다. 부분 수정 금지.
3. 각 showcase 폴더 README 맨 위에 `원본 경로`와 `복제 날짜`를 반드시 적습니다.

복제는 `tools/make_showcase.ps1`로 합니다:

```powershell
.\tools\make_showcase.ps1 -Source 20261030_PORJECT_SENSOT_UART -Name sensor_uart_system
```

## 등재 현황

| showcase 폴더 | 원본 | 복제 날짜 |
|---|---|---|
| [`sensor_uart_system`](sensor_uart_system/) | `20261030_PORJECT_SENSOT_UART` | 2026-12-02 |
| [`rv32i_cpu`](rv32i_cpu/) | 로컬 프로젝트 폴더 `rv32i_ 프로젝트진행` (설계 과정은 `20261203_rv32i`) | 2026-12-19 |

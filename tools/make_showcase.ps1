<#
  완성된 날짜 폴더를 showcase/ 로 복제합니다. 기존 폴더가 있으면 지우고 다시 복제합니다.

  Vivado 프로젝트 구조(.srcs/...)를 그대로 옮기지 않고 읽기 좋은 평면 구조로 재배치합니다:
      rtl/  tb/  constraints/  docs/
  원본(날짜 폴더)에는 Vivado 구조가 그대로 남아 있으므로, 둘 중 어느 쪽도 잃지 않습니다.

  사용 예:
    .\tools\make_showcase.ps1 -Source 20261030_PORJECT_SENSOT_UART -Name sensor_uart_system
#>
param(
  [Parameter(Mandatory=$true)][string]$Source,
  [Parameter(Mandatory=$true)][string]$Name
)
$repo = Split-Path -Parent $PSScriptRoot
$src  = Join-Path $repo $Source
$dst  = Join-Path $repo "showcase\$Name"
if (-not (Test-Path $src)) { Write-Error "원본 폴더 없음: $src"; exit 1 }
if (Test-Path $dst) { Write-Host "기존 $Name 삭제 후 재복제" -ForegroundColor Yellow; Remove-Item $dst -Recurse -Force }

foreach ($d in 'rtl','tb','constraints','docs') { New-Item -ItemType Directory -Path (Join-Path $dst $d) -Force | Out-Null }

# Vivado 자동 생성 폴더는 제외하고, 소스 위치별로 분류
$skip = '\.runs\\|\.sim\\|\.cache\\|\.gen\\|\.hw\\|\.ip_user_files\\|\.Xil\\'
$files = Get-ChildItem $src -Recurse -File | Where-Object { $_.FullName -notmatch $skip }

$n = @{ rtl=0; tb=0; constraints=0; docs=0 }
foreach ($f in $files) {
    $rel = $f.FullName.Substring($src.Length).TrimStart('\')
    $sub = switch -Regex ($rel) {
        'sim_1\\'     { 'tb' }
        'constrs_1\\' { 'constraints' }
        '\.(v|sv|svh)$' { 'rtl' }
        '\.(md|png|jpg|drawio|pdf|html)$' { 'docs' }
        default { $null }
    }
    if ($null -eq $sub) { continue }
    if ($f.Extension -in '.xpr','.wcfg','.jou','.log','.str','.dcp','.wdb','.bit','.zip') { continue }
    if ($f.Name -eq 'README.md' -and $rel -eq 'README.md') { continue }   # 날짜 폴더 README 는 가져오지 않음
    Copy-Item $f.FullName (Join-Path (Join-Path $dst $sub) $f.Name) -Force
    $n[$sub]++
}

$stamp = Get-Date -Format 'yyyy-MM-dd'
@"
# $Name

> **원본 경로**: ``$Source/``
> **복제 날짜**: $stamp
> **읽기 전용 스냅샷** — 수정은 원본 폴더에서만 하고, 이 폴더는 다시 복제하세요.

| 항목 | 내용 |
|---|---|
| RTL | $($n['rtl'])개 |
| Testbench | $($n['tb'])개 |
| 제약 | $($n['constraints'])개 |

## 구조

<!-- TODO: top module 과 하위 블록 계층 -->

## TODO

- [ ] 동작 파형 캡처를 docs/ 에 추가
- [ ] 블록도 추가
- [ ] 설계 중 겪은 문제·수정 이력 정리

원본 폴더: [../../$Source/](../../$Source/)
"@ | Set-Content -Path (Join-Path $dst 'README.md') -Encoding UTF8

Write-Host "완료: showcase\$Name  (rtl $($n['rtl']) / tb $($n['tb']) / constraints $($n['constraints']) / docs $($n['docs']))" -ForegroundColor Green
Write-Host "showcase\README.md 의 '등재 현황' 표에 한 줄 추가하세요." -ForegroundColor Cyan

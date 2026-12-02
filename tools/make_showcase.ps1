<#
  완성된 날짜 폴더를 showcase/ 로 복제합니다. 기존 폴더가 있으면 지우고 다시 복제합니다.
  Vivado 자동 생성물(.runs/.sim/.cache/.gen/.hw/.ip_user_files/.Xil)과 .xpr/.wcfg 는 제외합니다.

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

$exclDir = @('.runs','.sim','.cache','.gen','.hw','.ip_user_files','.Xil')
robocopy $src $dst /E /NFL /NDL /NJH /NJS /XF *.xpr *.wcfg *.jou *.log *.str *.dcp *.wdb *.bit | Out-Null
Get-ChildItem $dst -Recurse -Directory |
  Where-Object { $d=$_.Name; $exclDir | Where-Object { $d -like "*$_" } } |
  ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }

$stamp = Get-Date -Format 'yyyy-MM-dd'
@"
# $Name

> **원본 경로**: ``$Source/``
> **복제 날짜**: $stamp
> **읽기 전용 스냅샷** — 수정은 원본 폴더에서만 하고, 이 폴더는 다시 복제하세요.

원본 폴더의 README: [../../$Source/README.md](../../$Source/README.md)
"@ | Set-Content -Path (Join-Path $dst 'README.md') -Encoding UTF8

Write-Host "완료: showcase\$Name  (원본 $Source, $stamp)" -ForegroundColor Green
Write-Host "showcase/README.md 의 '등재 현황' 표에 한 줄 추가하세요." -ForegroundColor Cyan

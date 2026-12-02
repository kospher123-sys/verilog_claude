<#
  versions/ 안의 두 버전 사이 diff를 CHANGELOG.md에 붙일 형태로 출력합니다.

  사용 예:
    .\tools\gen_diff.ps1 -Project 20261106_counter_sv `
        -From versions\tb_counter256_sv_v1_problem.sv `
        -To   versions\tb_counter256_sv_v2_fixed.sv

  결과는 클립보드에도 복사되므로 CHANGELOG.md에 바로 붙여넣으면 됩니다.
#>
param(
  [Parameter(Mandatory=$true)][string]$Project,
  [Parameter(Mandatory=$true)][string]$From,
  [Parameter(Mandatory=$true)][string]$To
)
$repo = Split-Path -Parent $PSScriptRoot
$a = Join-Path $repo (Join-Path $Project $From)
$b = Join-Path $repo (Join-Path $Project $To)
foreach ($p in @($a,$b)) { if (-not (Test-Path $p)) { Write-Error "파일 없음: $p"; exit 1 } }

$out = New-Object System.Collections.Generic.List[string]
$out.Add('```diff')
if (Get-Command git -ErrorAction SilentlyContinue) {
  # git diff --no-index 는 추적되지 않은 파일끼리도 통합 diff를 만들어 줍니다
  git diff --no-index --unified=3 -- "$a" "$b" 2>$null | ForEach-Object { $out.Add($_) }
} else {
  Compare-Object (Get-Content $a) (Get-Content $b) |
    ForEach-Object { $s = if ($_.SideIndicator -eq '=>') {'+'} else {'-'}; $out.Add("$s$($_.InputObject)") }
}
$out.Add('```')
$text = $out -join "`n"
$text
try { $text | Set-Clipboard; Write-Host "`n(클립보드에 복사됨)" -ForegroundColor Green } catch {}

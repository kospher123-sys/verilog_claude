<#
  GitHub 재구성 결과를 로컬 C:\work\26_AI_CAMP_2 에 반영합니다.

  주의: 이번 커밋은 .xpr / .wcfg 를 git 에서 삭제했습니다. 그냥 `git pull` 하면
  로컬 Vivado 프로젝트 파일(.xpr)도 디스크에서 지워집니다. 이 스크립트는
  pull 전에 .xpr/.wcfg 를 백업하고, pull 후 제자리에 되돌려 놓습니다.
  (.gitignore 에 추가했으므로 복원 후에는 다시 커밋되지 않습니다.)

  사용법:  cd C:\work\26_AI_CAMP_2 ;  .\tools\sync_local.ps1
#>
$repo = (Get-Location).Path
$bk   = Join-Path $env:TEMP ("vivado_xpr_backup_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
New-Item -ItemType Directory -Path $bk -Force | Out-Null

Write-Host "[1/5] .xpr / .wcfg 백업 -> $bk" -ForegroundColor Cyan
$files = Get-ChildItem -Path $repo -Recurse -Include *.xpr,*.wcfg -File -ErrorAction SilentlyContinue
foreach ($f in $files) {
    $rel = $f.FullName.Substring($repo.Length).TrimStart('\')
    $dst = Join-Path $bk $rel
    New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
    Copy-Item $f.FullName $dst -Force
}
Write-Host "      $($files.Count) 개 백업 완료"

Write-Host "[2/5] 로컬 변경사항 임시 보관 (git stash)" -ForegroundColor Cyan
git stash push -u -m "sync_local before pull" | Out-Null

Write-Host "[3/5] git pull" -ForegroundColor Cyan
git pull --rebase=false
if ($LASTEXITCODE -ne 0) { Write-Error "pull 실패. 백업은 $bk 에 있습니다."; exit 1 }

Write-Host "[4/5] .xpr / .wcfg 복원" -ForegroundColor Cyan
$restored = 0
Get-ChildItem -Path $bk -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($bk.Length).TrimStart('\')
    $dst = Join-Path $repo $rel
    $dir = Split-Path $dst
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Copy-Item $_.FullName $dst -Force
    $restored++
}
Write-Host "      $restored 개 복원"

Write-Host "[5/5] 폴더명 변경에 따른 잔여 폴더 확인" -ForegroundColor Cyan
foreach ($pair in @(@('20261007','20261007_blk_nblk'), @('20261013','20261013_fsm_counter_fnd'))) {
    $old = Join-Path $repo $pair[0]
    if (Test-Path $old) {
        Write-Host "      '$($pair[0])' 에 Vivado 자동생성물(.runs/.sim/.cache 등)이 남아 있습니다." -ForegroundColor Yellow
        Write-Host "      -> '$($pair[1])' 로 옮기거나, 프로젝트를 다시 열지 않을 거면 삭제하세요." -ForegroundColor Yellow
    }
}
Write-Host ""
Write-Host "완료. 백업 보관 위치: $bk (문제 없으면 삭제하세요)" -ForegroundColor Green
Write-Host "git stash 에 보관한 로컬 변경이 있으면 'git stash pop' 으로 꺼내세요." -ForegroundColor Green

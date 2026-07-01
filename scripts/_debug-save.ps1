$Title = "debug-note"
$BodyFile = Join-Path $PSScriptRoot "_archive-body.tmp.md"
$cfg = & (Join-Path $PSScriptRoot 'Get-StudyConfig.ps1')
$BasePath = $cfg.BasePath
if (-not (Test-Path -LiteralPath $BodyFile)) {
    Write-Host "Create $BodyFile first"
    exit 1
}
$Content = Get-Content -LiteralPath $BodyFile -Raw -Encoding UTF8
$now = Get-Date
$monthFolder = "{0}{1}{2}" -f $now.Month, [char]0x6708, [char]0x4efd
$dayFolder = "{0}{1}{2}{3}" -f $now.Month, [char]0x6708, $now.Day, [char]0x65e5
$dir = Join-Path $BasePath (Join-Path $monthFolder $dayFolder)
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$fileStem = $Title.Trim()
$outPath = Join-Path $dir ("{0:D2} {1}-{2}.md" -f 99, $fileStem, $now.ToString("HHmmss"))
[System.IO.File]::WriteAllText($outPath, $Content, (New-Object System.Text.UTF8Encoding $false))
Write-Host "OK: $outPath"

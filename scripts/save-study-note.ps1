param(
    [Parameter(Mandatory = $true)]
    [string]$Title,
    [string]$Content = "",
    [string]$BodyFile = "",
    [string]$BasePath = ""
)

$ErrorActionPreference = "Stop"

$cfg = & (Join-Path $PSScriptRoot 'Get-StudyConfig.ps1')
if (-not $BasePath) { $BasePath = $cfg.BasePath }

function Get-SafeFileName([string]$Text) {
    $name = $Text.Trim()
    if (-not $name) { return "note" }
    foreach ($c in [System.IO.Path]::GetInvalidFileNameChars()) {
        $name = $name.Replace([string]$c, '')
    }
    $name = $name.Trim().TrimEnd('.')
    if (-not $name) { return "note" }
    return $name
}

# 当日目录下已有文件的最大序号 + 1（序号格式 01、02…）
function Get-NextSequenceNumber([string]$Dir) {
    $max = 0
    if (-not (Test-Path -LiteralPath $Dir)) { return 1 }
    Get-ChildItem -LiteralPath $Dir -Filter '*.md' -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.Name -match '^(\d{2}) ') {
            $n = [int]$Matches[1]
            if ($n -gt $max) { $max = $n }
        }
    }
    return $max + 1
}

if ($BodyFile) {
    if (-not (Test-Path -LiteralPath $BodyFile)) { throw "BodyFile not found" }
    $Content = Get-Content -LiteralPath $BodyFile -Raw -Encoding UTF8
}
if (-not $Content) { throw "Content is empty" }

$now = Get-Date
$monthFolder = "{0}{1}{2}" -f $now.Month, [char]0x6708, [char]0x4efd
$dayFolder = "{0}{1}{2}{3}" -f $now.Month, [char]0x6708, $now.Day, [char]0x65e5

$dir = Join-Path $BasePath (Join-Path $monthFolder $dayFolder)
New-Item -ItemType Directory -Force -Path $dir | Out-Null

$fileStem = Get-SafeFileName $Title
$seq = Get-NextSequenceNumber $dir
$timeSuffix = $now.ToString("HHmmss")
# 文件名：{序号} {短主题名}-{HHmmss}.md，序号与主题名之间空一格
$outPath = Join-Path $dir ("{0:D2} {1}-{2}.md" -f $seq, $fileStem, $timeSuffix)
[System.IO.File]::WriteAllText($outPath, $Content, (New-Object System.Text.UTF8Encoding $false))
Write-Output $outPath

if ($cfg.GitEnabled -and $cfg.RemoteUrl) {
    $syncScript = Join-Path $PSScriptRoot "sync-study-repo.ps1"
    if (Test-Path -LiteralPath $syncScript) {
        $commitMsg = "docs(study): 归档 $Title"
        & powershell -NoProfile -ExecutionPolicy Bypass -File $syncScript `
            -RepoPath $BasePath -RemoteUrl $cfg.RemoteUrl -CommitMessage $commitMsg -All
    }
}

param(
    [string]$BasePath = ""
)

$ErrorActionPreference = "Stop"

$cfg = & (Join-Path $PSScriptRoot 'Get-StudyConfig.ps1')
if (-not $BasePath) { $BasePath = $cfg.BasePath }

# 按文件名末尾 HHmmss 排序，为当日目录内 md 重排 01、02…（序号后空一格）
function Rename-DayFolderNotes([string]$DayDir) {
    $files = Get-ChildItem -LiteralPath $DayDir -Filter '*.md' -File -ErrorAction SilentlyContinue
    if (-not $files -or $files.Count -eq 0) { return }

    $sorted = $files | Sort-Object {
        if ($_.Name -match '-(\d{6})\.md$') { $Matches[1] } else { $_.Name }
    }, Name

    $i = 1
    $tempRenames = @()
    foreach ($f in $sorted) {
        $stem = $f.BaseName
        $time = "000000"
        if ($stem -match '^(\d{2}) (.+)-(\d{6})$') {
            $stem = $Matches[2]
            $time = $Matches[3]
        } elseif ($stem -match '^(.+)-(\d{6})$') {
            $stem = $Matches[1]
            $time = $Matches[2]
        }
        $tempName = Join-Path $DayDir ("__renumber_{0:D3}__.md" -f $i)
        Rename-Item -LiteralPath $f.FullName -NewName (Split-Path $tempName -Leaf)
        $tempRenames += [PSCustomObject]@{ Temp = (Split-Path $tempName -Leaf); Seq = $i; Stem = $stem; Time = $time }
        $i++
    }

    foreach ($item in $tempRenames) {
        $finalName = "{0:D2} {1}-{2}.md" -f $item.Seq, $item.Stem, $item.Time
        Rename-Item -LiteralPath (Join-Path $DayDir $item.Temp) -NewName $finalName
        Write-Output (Join-Path $DayDir $finalName)
    }
}

if (-not (Test-Path -LiteralPath $BasePath)) {
    Write-Output "NO_NOTES: $BasePath"
    return
}

Get-ChildItem -LiteralPath $BasePath -Directory | ForEach-Object {
    $monthDir = $_.FullName
    Get-ChildItem -LiteralPath $monthDir -Directory | ForEach-Object {
        Rename-DayFolderNotes $_.FullName
    }
}

if ($cfg.GitEnabled -and $cfg.RemoteUrl) {
    $syncScript = Join-Path $PSScriptRoot "sync-study-repo.ps1"
    if (Test-Path -LiteralPath $syncScript) {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $syncScript `
            -RepoPath $BasePath -RemoteUrl $cfg.RemoteUrl -CommitMessage "docs(study): 重排学习笔记序号" -All
    }
}

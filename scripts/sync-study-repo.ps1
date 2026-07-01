param(
    [string]$RepoPath = "",
    [string]$RemoteUrl = "",
    [Parameter(Mandatory = $true)]
    [string]$CommitMessage,
    [string[]]$Files = @(),
    [switch]$All,
    [switch]$SkipSkillsSync
)

$ErrorActionPreference = "Stop"

$cfg = & (Join-Path $PSScriptRoot 'Get-StudyConfig.ps1')
if (-not $RepoPath) { $RepoPath = $cfg.BasePath }
if (-not $RemoteUrl) { $RemoteUrl = $cfg.RemoteUrl }

if (-not $RemoteUrl) {
    Write-Output "GIT_SKIPPED: 未配置远程仓库（复制 scripts/config.ps1.example 为 config.ps1 并设置 RemoteUrl）"
    return
}

if (-not $SkipSkillsSync) {
    $skillsSync = Join-Path $PSScriptRoot "sync-skills-to-repo.ps1"
    if (Test-Path -LiteralPath $skillsSync) {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $skillsSync -RepoPath $RepoPath
    }
}

if (-not (Test-Path -LiteralPath $RepoPath)) {
    New-Item -ItemType Directory -Force -Path $RepoPath | Out-Null
}

Push-Location $RepoPath
try {
    if (-not (Test-Path -LiteralPath ".git")) {
        git init | Out-Null
        git branch -M main 2>$null
    }

    $remotes = @(git remote 2>$null)
    if ($remotes -notcontains "origin") {
        git remote add origin $RemoteUrl
    } else {
        git remote set-url origin $RemoteUrl
    }

    # 笔记与 skills 同仓：默认全量 staging，避免漏推 skills 变更
    if ($All -or $Files.Count -eq 0) {
        git add -A
    } else {
        foreach ($f in $Files) {
            if (-not (Test-Path -LiteralPath $f)) { throw "File not found: $f" }
            git add -- "$f"
        }
        git add -A -- skills 2>$null
    }

    $pending = git status --porcelain
    if (-not $pending) {
        Write-Output "NO_CHANGES"
        return
    }

    git commit -m $CommitMessage

    $branch = (git rev-parse --abbrev-ref HEAD).Trim()
    git push -u origin $branch
    Write-Output "PUSHED"
} finally {
    Pop-Location
}

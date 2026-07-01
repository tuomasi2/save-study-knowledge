param(
    [string]$RepoPath = "",
    [string]$SourceSkill = "$env:USERPROFILE\.cursor\skills\save-study-knowledge",
    [string]$SkillName = "save-study-knowledge"
)

$ErrorActionPreference = "Stop"

$cfg = & (Join-Path $PSScriptRoot 'Get-StudyConfig.ps1')
if (-not $RepoPath) { $RepoPath = $cfg.BasePath }

if (-not (Test-Path -LiteralPath $SourceSkill)) {
    throw "Source skill not found: $SourceSkill"
}

$destRoot = Join-Path $RepoPath "skills"
$destSkill = Join-Path $destRoot $SkillName
New-Item -ItemType Directory -Force -Path $destRoot | Out-Null

if (Test-Path -LiteralPath $destSkill) {
    Remove-Item -LiteralPath $destSkill -Recurse -Force
}

Copy-Item -LiteralPath $SourceSkill -Destination $destSkill -Recurse -Force
Write-Output $destSkill

$ErrorActionPreference = "Stop"

$desktop = [Environment]::GetFolderPath('Desktop')
$config = [ordered]@{
    BasePath   = Join-Path $desktop '学习笔记'
    GitEnabled = $false
    RemoteUrl  = ''
}

$configFile = Join-Path $PSScriptRoot 'config.ps1'
if (Test-Path -LiteralPath $configFile) {
    . $configFile
    if ($StudyNotesBasePath) { $config.BasePath = $StudyNotesBasePath }
    if ($null -ne $StudyNotesGitEnabled) { $config.GitEnabled = [bool]$StudyNotesGitEnabled }
    if ($StudyNotesRemoteUrl) { $config.RemoteUrl = $StudyNotesRemoteUrl }
}

return [PSCustomObject]$config

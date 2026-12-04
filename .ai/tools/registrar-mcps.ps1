#Requires -Version 7.0
[CmdletBinding()]
param([switch]$IncludeSongForge)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$runtime = Join-Path $env:LOCALAPPDATA 'JogoDeCorridaAI/corrida-audio'
$ffprobe = (Get-Command ffprobe.exe).Source

New-Item -Path $runtime -ItemType Directory -Force | Out-Null
foreach ($name in 'audio_mcp.py', 'pyproject.toml', 'uv.lock') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $runtime -Force
}
uv sync --project $runtime --locked --python 3.11

$python = Join-Path $runtime '.venv/Scripts/python.exe'
$audio = Join-Path $runtime 'audio_mcp.py'
codex mcp add corrida-audio --env "CORRIDA_PROJECT_ROOT=$project" --env "CORRIDA_FFPROBE=$ffprobe" -- $python $audio
if ($IncludeSongForge) {
    $songforge = (Get-Command songforge-mcp.exe).Source
    codex mcp add corrida-songforge -- $songforge
}

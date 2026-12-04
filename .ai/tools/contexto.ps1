#Requires -Version 7.0
param([ValidateRange(1,100)][int]$MaxLines = 30)
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
git -C $root status -sb | Select-Object -First $MaxLines
git -C $root diff --stat | Select-Object -First $MaxLines
git -C $root diff --cached --stat | Select-Object -First $MaxLines
git -C $root log -3 --oneline

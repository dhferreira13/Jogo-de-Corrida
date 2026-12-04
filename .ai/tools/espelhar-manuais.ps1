#Requires -Version 7.0
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$drive = Join-Path $root 'assets/drive'
$target = Join-Path $drive '_AI_Skills_e_Agentes'
$manual = 'CONTEXTO-FERRAMENTAS-E-SKILLS.md'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $root $manual) -Destination (Join-Path $drive $manual) -Force
$context = Join-Path $target 'context'
New-Item -ItemType Directory -Path $context -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $root '.ai/context/canva-concepts.json') -Destination $context -Force
foreach ($name in 'skills', 'agents', 'vendor') {
    $source = Join-Path $root ".ai/$name"
    foreach ($file in Get-ChildItem -LiteralPath $source -Recurse -File) {
        if ($file.Extension -ne '.md' -and $file.Name -ne 'LICENSE') { continue }
        $relative = [IO.Path]::GetRelativePath($source, $file.FullName)
        $destination = Join-Path $target "$name/$relative"
        New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
        Copy-Item -LiteralPath $file.FullName -Destination $destination -Force
    }
}

#Requires -Version 7.0
[CmdletBinding()]
param(
    [switch]$Initialize,
    [switch]$DryRun,
    [switch]$Maintenance,
    [switch]$AllowPublicGitHub,
    [ValidateRange(1, 100)][int]$MaxDeletePercent = 20,
    [ValidateRange(1, 100000)][int]$MaxGitDeletes = 25
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'Never'
$root = $PSScriptRoot
$assets = Join-Path $root 'assets/drive'
$state = Join-Path $root '.git/sync-projeto'
$initialized = Join-Path $state 'initialized'
$remote = 'jogo_corrida:'
$repo = 'dhferreira13/Jogo-de-Corrida'
$origin = "https://github.com/$repo.git"
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ')
$lock = $null

function Write-Log([string]$Message) {
    $line = "[$(Get-Date -Format o)] $Message"
    Add-Content -LiteralPath (Join-Path $state 'sync.log') -Value $line
    Write-Host $line
}

function Invoke-Checked([string]$Program, [string[]]$Arguments, [switch]$Quiet) {
    $output = @(& $Program @Arguments 2>&1 | ForEach-Object { "$_" })
    $code = $LASTEXITCODE
    if (!$Quiet -or $code -ne 0) {
        foreach ($line in $output) { Write-Log $line }
    }
    if ($code -ne 0) { throw "$Program $($Arguments[0]) falhou com código $code." }
    $output
}

function Invoke-Git([string[]]$Arguments, [switch]$Quiet) {
    Invoke-Checked git (@('-C', $root) + $Arguments) -Quiet:$Quiet
}

function Assert-GitDeletes([string[]]$Range, [string]$Base) {
    $deleted = @(Invoke-Git (@('diff', '--no-renames', '--diff-filter=D', '--name-only') + $Range + @('--')) -Quiet)
    $tracked = @(Invoke-Git @('ls-tree', '-r', '--name-only', $Base) -Quiet).Count
    if ($deleted.Count -gt $MaxGitDeletes -or ($deleted.Count -gt 0 -and 100 * $deleted.Count -gt $MaxDeletePercent * $tracked)) {
        throw "Git bloqueou $($deleted.Count) exclusões em $tracked arquivos rastreados. Revise o diff."
    }
}

function Save-Changes {
    if (@(Invoke-Git @('status', '--porcelain=v1', '--untracked-files=all') -Quiet).Count -eq 0) { return }
    Invoke-Git @('add', '-A') | Out-Null
    Assert-GitDeletes @('--cached', 'HEAD') 'HEAD'
    if (@(Invoke-Git @('diff', '--cached', '--name-only') -Quiet).Count -gt 0) {
        Invoke-Checked $gitleaks @('git', '--staged', '--redact=100', '--no-banner', $root) -Quiet | Out-Null
        Invoke-Git @('commit', '-m', "chore(sync): atualização automática Drive/Local [$stamp]") | Out-Null
    }
}

function Assert-DrivePaths {
    $listing = Invoke-Checked $rclone (@('lsjson', $remote, '-R', '--no-modtime', '--no-mimetype', '--log-file', $logPath) + $driveOptions + @('--filter-from', $filters)) -Quiet
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($item in (($listing -join "`n") | ConvertFrom-Json)) {
        if (!$seen.Add($item.Path)) { throw "Caminho duplicado no Drive para Windows: $($item.Path)" }
        foreach ($part in ($item.Path -split '/')) {
            if ($part -match '[<>:"\\|?*\x00-\x1F]|[ .]$|^(CON|PRN|AUX|NUL|COM[1-9¹²³]|LPT[1-9¹²³])(?:\.|$)') {
                throw "Nome incompatível com Windows no Drive: $($item.Path)"
            }
        }
    }
}

function Invoke-DriveSync([switch]$FirstRun) {
    Assert-DrivePaths
    $options = @(
        'bisync', $remote, $assets, '--filters-file', $filters,
        '--workdir', (Join-Path $state 'bisync'),
        '--max-delete', "$MaxDeletePercent", '--compare', 'size,modtime',
        '--resilient', '--recover', '--max-lock', '10m', '--create-empty-src-dirs',
        '--conflict-resolve', 'none', '--suffix-keep-extension',
        '--conflict-loser', 'num', '--conflict-suffix', "conflito-$stamp",
        '--backup-dir1', "${remote}._sync-backup/$stamp",
        '--backup-dir2', (Join-Path $state "backup/$stamp"), '--log-level', 'INFO', '--log-file', $logPath
    ) + $driveOptions
    if (!$DryRun -or !$FirstRun) { $options += '--check-access' }
    if ($FirstRun) { $options += @('--resync', '--resync-mode', 'path1') }
    if ($DryRun) { $options += '--dry-run' }
    Invoke-Checked $rclone $options | Out-Null
}

try {
    if (!(Test-Path -LiteralPath (Join-Path $root '.git') -PathType Container)) {
        throw 'Execute o script na cópia principal do repositório.'
    }
    New-Item -ItemType Directory -Path $state -Force | Out-Null
    try {
        $lock = [IO.File]::Open((Join-Path $state 'run.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    } catch [IO.IOException] {
        Write-Host 'Outra execução está usando o estado da sincronização.'
        exit 2
    }

    Write-Log "Início. Inicialização=$Initialize Simulação=$DryRun"
    if ((Test-Path -LiteralPath (Join-Path $state 'maintenance')) -and !$Maintenance) {
        Write-Log 'Ciclo adiado por manutenção local.'
        exit 0
    }
    if ((Invoke-Git @('branch', '--show-current') -Quiet) -ne 'main') { throw 'Selecione a branch main.' }
    foreach ($operation in @('rebase-merge', 'rebase-apply', 'MERGE_HEAD', 'CHERRY_PICK_HEAD', 'REVERT_HEAD', 'sequencer')) {
        if (Test-Path -LiteralPath (Join-Path $root ".git/$operation")) {
            throw "Operação Git pendente ($operation). Resolva antes de sincronizar."
        }
    }
    if ((Invoke-Git @('remote', 'get-url', 'origin') -Quiet) -ne $origin -or
        (Invoke-Git @('remote', 'get-url', '--push', 'origin') -Quiet) -ne $origin) {
        throw "As URLs de fetch e push de origin devem ser $origin."
    }
    if (!$DryRun -and !$AllowPublicGitHub) {
        $visibility = Invoke-Checked gh @('api', "repos/$repo", '--jq', '.visibility') -Quiet
        if ($visibility -ne 'private') {
            throw 'Repositório público. Use um repositório privado ou confirme a publicação com -AllowPublicGitHub.'
        }
    }
    if ($Initialize -and !$DryRun -and (Test-Path -LiteralPath $initialized)) {
        throw 'Bisync já inicializado. Consulte o procedimento de recuperação.'
    }
    if (!$Initialize -and !(Test-Path -LiteralPath $initialized)) {
        throw 'Execute primeiro -Initialize -DryRun e depois -Initialize.'
    }

    $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    $rclone = (Get-Command rclone.exe -ErrorAction SilentlyContinue).Source
    if (!$rclone) { throw 'rclone.exe não encontrado. Instale com winget.' }
    $logPath = Join-Path $state 'sync.log'
    $filters = Join-Path $state 'drive.filters'
    Copy-Item -LiteralPath (Join-Path $root 'ops/drive.filters') -Destination $filters -Force
    $driveOptions = @(
        '--drive-root-folder-id', '15275MJlP1a1lQ5D3BnYbbGFeNQ4gQSic',
        '--drive-export-formats', 'docx,xlsx,pptx,svg', '--drive-skip-shortcuts',
        '--drive-use-trash=true', '--fast-list'
    )
    if (!(Test-Path -LiteralPath $assets -PathType Container) -or
        ((!$DryRun -or !$Initialize) -and !(Test-Path -LiteralPath (Join-Path $assets 'RCLONE_TEST') -PathType Leaf))) {
        throw 'Pasta de assets ou marcador RCLONE_TEST ausente. Consulte o guia.'
    }
    if ($DryRun) {
        Invoke-DriveSync -FirstRun:$Initialize
        Write-Log 'Simulação concluída.'
        exit 0
    }

    $gitleaks = (Get-Command gitleaks.exe -ErrorAction SilentlyContinue).Source
    if (!$gitleaks) { throw 'Instale Gitleaks antes de sincronizar com os destinos públicos.' }
    Invoke-Checked $gitleaks @('dir', '--redact=100', '--no-banner', '--max-archive-depth=1', $assets) -Quiet | Out-Null
    Invoke-Git @('lfs', 'version') -Quiet | Out-Null
    Invoke-Git @('fetch', 'origin', 'main') | Out-Null
    $base = Invoke-Git @('merge-base', 'HEAD', 'origin/main') -Quiet
    Assert-GitDeletes @($base, 'origin/main') $base
    Invoke-DriveSync -FirstRun:$Initialize
    if ($Initialize) { Set-Content -LiteralPath $initialized -Value $stamp }

    # Registre o diretório de trabalho antes do rebase para preservar as duas histórias.
    Save-Changes
    $before = Invoke-Git @('rev-parse', 'HEAD') -Quiet
    Invoke-Git @('-c', 'rebase.autoStash=false', 'pull', '--rebase', 'origin', 'main') | Out-Null
    $remoteChanges = @(Invoke-Git @('diff', '--name-only', $before, 'HEAD', '--', 'assets/drive') -Quiet)
    if ($remoteChanges.Count -gt 0) {
        Invoke-DriveSync
        Save-Changes
    }
    Invoke-Checked $gitleaks @('git', '--redact=100', '--no-banner', '--log-opts=origin/main..HEAD', $root) -Quiet | Out-Null
    Invoke-Git @('push', 'origin', 'main') | Out-Null
    Write-Log 'Sincronização concluída.'
} catch {
    $message = $_.Exception.Message
    if ($lock) { Write-Log "ERRO: $message" }
    [Console]::Error.WriteLine($message)
    exit 1
} finally {
    if ($lock) { $lock.Dispose() }
}

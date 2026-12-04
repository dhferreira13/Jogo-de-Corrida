#Requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet(5, 10)][int]$Minutes = 5,
    [switch]$AllowPublicGitHub,
    [pscredential]$Credential
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $root 'sync-projeto.ps1'
if (!(Test-Path -LiteralPath (Join-Path $root '.git/sync-projeto/initialized'))) {
    throw 'Faça a sincronização inicial antes de registrar a tarefa.'
}

$account = [Security.Principal.WindowsIdentity]::GetCurrent()
if (!$Credential) {
    $Credential = Get-Credential -UserName $account.Name -Message 'Digite a senha da conta Windows que autorizou o rclone e o GitHub. O PIN do Windows Hello não serve.'
}
$sid = ([Security.Principal.NTAccount]::new($Credential.UserName)).Translate([Security.Principal.SecurityIdentifier]).Value
if ($sid -ne $account.User.Value) { throw 'Use a mesma conta Windows que executou a sincronização inicial.' }

$executablePath = Join-Path $env:LOCALAPPDATA 'Microsoft/WindowsApps/pwsh.exe'
if (!(Test-Path -LiteralPath $executablePath -PathType Leaf)) {
    $executablePath = Join-Path $PSHOME 'pwsh.exe'
}
$executable = [Security.SecurityElement]::Escape($executablePath)
$arguments = '-NoLogo -NoProfile -NonInteractive -WindowStyle Hidden -File "' + $scriptPath + '"'
if ($AllowPublicGitHub) { $arguments += ' -AllowPublicGitHub' }
$arguments = [Security.SecurityElement]::Escape($arguments)
$directory = [Security.SecurityElement]::Escape($root)
$start = (Get-Date).AddMinutes(1).ToString('yyyy-MM-ddTHH:mm:ss')
$xml = @"
<Task version="1.3" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <Triggers>
    <TimeTrigger>
      <Repetition><Interval>PT${Minutes}M</Interval></Repetition>
      <StartBoundary>$start</StartBoundary>
      <Enabled>true</Enabled>
    </TimeTrigger>
    <BootTrigger><Enabled>true</Enabled><Delay>PT1M</Delay></BootTrigger>
  </Triggers>
  <Principals>
    <Principal id="SyncUser">
      <UserId>$sid</UserId><LogonType>Password</LogonType><RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>true</RunOnlyIfNetworkAvailable>
    <ExecutionTimeLimit>PT2H</ExecutionTimeLimit>
  </Settings>
  <Actions Context="SyncUser">
    <Exec><Command>$executable</Command><Arguments>$arguments</Arguments><WorkingDirectory>$directory</WorkingDirectory></Exec>
  </Actions>
</Task>
"@

$task = @{
    TaskName = 'Jogo de Corrida - Sync'
    Xml = $xml
    User = $Credential.UserName
    Password = $Credential.GetNetworkCredential().Password
}
try {
    Register-ScheduledTask @task -Force
} finally {
    $task.Remove('Password')
}

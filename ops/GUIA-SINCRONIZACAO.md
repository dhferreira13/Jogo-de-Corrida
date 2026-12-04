# Sincronização do Jogo de Corrida

`assets/drive/` espelha a raiz do Google Drive, incluindo arquivos soltos e novas subpastas. `src/` é o espaço para código e acompanha o restante do projeto entre Windows e GitHub. O GitHub guarda arquivos e seus caminhos. Pastas vazias precisam de um arquivo para aparecer no Git.

O ciclo faz fetch e verifica exclusões remotas, sincroniza Drive e Windows, cria um commit local quando necessário, executa `git pull --rebase origin main` e envia `main`. Se o rebase trouxer mudanças em `assets/drive/`, o ciclo repassa essas mudanças ao Drive antes do push. Criar o commit antes do rebase permite trabalhar com alterações locais pendentes e recuperar a versão local pelo histórico. O ciclo usa a branch principal e pode incluir todo arquivo local visível ao Git, inclusive mudanças já em stage.

## 1. Preparar PowerShell e Git

Abra PowerShell 7 (`pwsh`). A estação deste projeto já tem Git, Git LFS e rclone instalados, e a cópia local já acompanha `origin/main`.

```powershell
Set-Location -LiteralPath "C:\Users\FERREIRA's DESKTOP\Desktop\Daniel\Jogo de Corrida"
$env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
git status -sb
git remote -v
git lfs install --local
gh auth status
# Se o Git HTTPS ainda não estiver autenticado, faça login e configure o helper.
# gh auth login
# gh auth setup-git
# Para instalar rclone em outra estação:
# winget install --id Rclone.Rclone --exact
```

Em uma nova cópia do projeto, use `git clone https://github.com/dhferreira13/Jogo-de-Corrida.git`. Para conectar uma pasta existente ainda sem Git, use estes comandos a partir da raiz e resolva eventuais colisões de checkout preservando os arquivos locais.

```powershell
git init -b main
git remote add origin https://github.com/dhferreira13/Jogo-de-Corrida.git
git fetch origin main
git switch --track -c main origin/main
```

## 2. Autorizar o rclone e simular

No login do navegador, use uma conta com acesso de edição à pasta. O escopo `drive` é necessário para aplicar edições e exclusões a itens existentes. O ID limita a raiz usada pelo script. Use um cliente OAuth próprio do tipo Desktop, especialmente para execução contínua. A documentação mostra como criar o cliente e explica os limites de refresh tokens de apps em modo de teste. [Configuração oficial do Google Drive no rclone](https://rclone.org/drive/#making-your-own-client-id)

```powershell
rclone config
```

Crie um remoto chamado `jogo_corrida`, escolha o backend `drive`, informe o cliente OAuth e escolha o escopo de leitura e escrita `drive`. Autorize no navegador. A raiz é passada explicitamente em cada operação.

```powershell
$driveRoot = '15275MJlP1a1lQ5D3BnYbbGFeNQ4gQSic'
rclone lsd jogo_corrida: --drive-root-folder-id $driveRoot
```

Na raiz do Drive, confira se existe apenas a pasta `Personagens ` com espaço final. Renomeie-a para `Personagens` no Drive para manter a mesma pasta e ID. Também é possível fazer pelo CLI com a conta recém-autorizada.

```powershell
rclone moveto 'jogo_corrida:Personagens ' 'jogo_corrida:Personagens' --drive-root-folder-id $driveRoot --dry-run
# Confira a origem e o destino, depois aplique.
rclone moveto 'jogo_corrida:Personagens ' 'jogo_corrida:Personagens' --drive-root-folder-id $driveRoot

.\sync-projeto.ps1 -Initialize -DryRun
Get-Content -LiteralPath '.git/sync-projeto/sync.log' -Tail 80
```

A simulação faz inventário e mostra o que o bisync inicial copiaria. No primeiro encontro de versões divergentes com o mesmo caminho, prevalece a versão do Drive e a versão substituída vai para o backup. Confira os caminhos, a abrangência do primeiro commit e a visibilidade do GitHub antes de aplicar. [Opções de inicialização e backup do bisync](https://rclone.org/bisync/)

Para diagnosticar só o rclone, este comando executa uma simulação inicial com estado separado. Use o script principal para aplicar as mudanças e registrar o estado de produção.

```powershell
$localDrive = (Resolve-Path -LiteralPath 'assets/drive').Path
$filterFile = (Resolve-Path -LiteralPath 'ops/drive.filters').Path
$options = @(
    '--drive-root-folder-id', $driveRoot,
    '--drive-export-formats', 'docx,xlsx,pptx,svg',
    '--drive-skip-shortcuts', '--drive-use-trash=true', '--fast-list',
    '--filters-file', $filterFile, '--compare', 'size,modtime',
    '--max-delete', '20', '--workdir', '.git/sync-projeto/diagnostico',
    '--resync', '--resync-mode', 'path1', '--dry-run', '--log-level', 'INFO'
)
rclone bisync 'jogo_corrida:' $localDrive @options
```

## 3. Inicializar e testar

O repositório estava público na inspeção inicial. Para publicar o projeto publicamente, inclua `-AllowPublicGitHub` em cada execução e no registro da tarefa. Se os arquivos devem ficar privados, ajuste a visibilidade do mesmo repositório no GitHub e execute sem esse parâmetro. Antes de publicar, revise as permissões de redistribuição e o conteúdo que será versionado.

```powershell
Set-Content -LiteralPath 'assets/drive/RCLONE_TEST' -Value 'Jogo de Corrida - marcador de acesso'
rclone copyto 'assets/drive/RCLONE_TEST' 'jogo_corrida:RCLONE_TEST' --drive-root-folder-id $driveRoot
if ($LASTEXITCODE) { throw 'O marcador não foi gravado no Drive.' }

# Projeto privado
$publish = @{}
# Para publicação pública, habilite a linha abaixo.
# $publish.AllowPublicGitHub = $true
.\sync-projeto.ps1 -Initialize @publish
git status -sb
git lfs ls-files
git ls-remote origin refs/heads/main
```

O marcador precisa permanecer nos dois lados. Na inicialização real, ele permite ao rclone interromper operações quando uma ponta estiver inacessível ou apontar para a pasta errada.

Valide antes de ligar a tarefa. Use um arquivo temporário único e confira a mesma revisão no log, no arquivo local, no Drive e na `main` do GitHub.

```powershell
$probe = 'sync-validacao-' + [guid]::NewGuid().ToString('N') + '.txt'
$localProbe = Join-Path 'assets/drive' $probe
$remoteProbe = "jogo_corrida:$probe"

# Windows → Drive e GitHub
Set-Content -LiteralPath $localProbe -Value 'teste Windows'
.\sync-projeto.ps1 @publish
rclone cat $remoteProbe --drive-root-folder-id $driveRoot
git show "origin/main:assets/drive/$probe"

# Drive → Windows e GitHub
('teste Drive ' + $probe) | rclone rcat $remoteProbe --drive-root-folder-id $driveRoot
if ($LASTEXITCODE) { throw 'A edição de teste no Drive falhou.' }
.\sync-projeto.ps1 @publish
Get-Content -LiteralPath $localProbe
git show "origin/main:assets/drive/$probe"
```

No GitHub, edite o mesmo arquivo na `main` com o texto `teste GitHub`. Execute o primeiro bloco abaixo e compare os conteúdos. Depois execute o segundo bloco para propagar a remoção e confira a ausência nas três pontas.

```powershell
.\sync-projeto.ps1 @publish
Get-Content -LiteralPath $localProbe
rclone cat $remoteProbe --drive-root-folder-id $driveRoot

Remove-Item -LiteralPath $localProbe
.\sync-projeto.ps1 @publish
Test-Path -LiteralPath $localProbe
rclone lsf jogo_corrida: --drive-root-folder-id $driveRoot --include "/$probe"
git ls-tree --name-only origin/main -- "assets/drive/$probe"
```

## 4. Registrar a tarefa

Use o mesmo usuário Windows que autorizou o rclone e o GitHub. Execute em PowerShell 7 elevado se o Windows exigir privilégios para o gatilho de inicialização. O Agendador pede a senha da conta Windows para executar em segundo plano sem sessão aberta. O comando registra um gatilho ao iniciar o Windows e outro a cada cinco minutos. Para dez minutos, passe `-Minutes 10`.

```powershell
.\ops\registrar-tarefa.ps1 -Minutes 5 @publish
Start-ScheduledTask -TaskName 'Jogo de Corrida - Sync'
Get-ScheduledTaskInfo -TaskName 'Jogo de Corrida - Sync'
Get-Content -LiteralPath '.git/sync-projeto/sync.log' -Tail 30
```

Confira `LastTaskResult = 0` depois que a tarefa terminar. A sincronização depende de o PC estar ligado e conectado. A trava no script também impede sobreposição entre uma execução manual e a agendada.

## Operação e recuperação

- **Docs e Sheets.** Docs sai como `.docx`, Sheets como `.xlsx`, Slides como `.pptx` e Drawings como `.svg`. Uma edição Office em um caminho que corresponde a um nativo existente pode ser importada no original e perder recursos do Google. Edite, renomeie ou mova nativos pelo Drive para preservar o tipo e o ID. Novos arquivos Office sobem como arquivos Office. Há limites de exportação da API, tipos sem formato compatível e atalhos do Drive são ignorados. Se um arquivo exportado coincidir com outro nome no Drive, resolva a colisão antes de continuar. [Documentação de nativos no bisync](https://rclone.org/bisync/#google-docs-and-other-files-of-unknown-size)
- **Conflitos.** Edições simultâneas diferentes no Drive e Windows preservam as duas versões em arquivos com sufixo de conflito. Se uma ponta excluir e a outra editar o mesmo arquivo, o bisync preserva a edição. Conflitos de rebase pausam o ciclo. Confira `git status`, resolva e execute `git add -- <caminho>` e `git rebase --continue`. Use `git rebase --abort` se precisar voltar ao commit local anterior ao rebase.
- **Exclusões.** O bisync tem limite inicial de 20% por ponta. O Git verifica o mesmo percentual e ainda limita o total a 25 arquivos por verificação. Confira o diff e os backups antes de usar `-MaxDeletePercent` ou `-MaxGitDeletes` numa execução manual para um lote esperado. As substituições e exclusões aplicadas pelo rclone podem gerar cópias em `._sync-backup/` no Drive e `.git/sync-projeto/backup/` no Windows. A lixeira do Drive e o histórico Git também ajudam a recuperar arquivos. Acompanhe a ocupação dos backups e do LFS.
- **Estado do bisync.** Após erro, leia `.git/sync-projeto/sync.log`. A execução normal tenta recuperar falhas transitórias. Se o rclone exigir resync, desative a tarefa, salve o estado e revise as duas pontas. Faça `-Initialize -DryRun`. Para aplicar após a revisão, renomeie `.git/sync-projeto/initialized` para guardar o marcador anterior, execute `-Initialize` e reabilite a tarefa após conferir o resultado. Um resync pode copiar de volta arquivos excluídos desde a última versão comum.
- **Escopo.** Credenciais e arquivos temporários ficam fora do fluxo. Nomes incompatíveis com Windows e colisões de maiúsculas/minúsculas no Drive pausam a execução. Arquivos LFS contam na cota do GitHub. [Git LFS no GitHub](https://docs.github.com/repositories/working-with-files/managing-large-files/about-git-large-file-storage)

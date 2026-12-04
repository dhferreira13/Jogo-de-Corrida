# Manual de ferramentas e skills do Jogo de Corrida

O repositório `dhferreira13/Jogo-de-Corrida` publica a branch `main`. O Agendador Windows roda `sync-projeto.ps1` ao iniciar o computador e a cada cinco minutos. A raiz do Drive `15275MJlP1a1lQ5D3BnYbbGFeNQ4gQSic` corresponde a `assets/drive/`.

## Inventário

| Pilar | Skill e agente Codex | Origem e finalidade |
|---|---|---|
| Jogo | `corrida-game-dev`, `.ai/skills/game-dev/SKILL.md`, `game-architect` | Briefs verificáveis, arquitetura, física de corrida, Godot e shaders. Referência Game Studios e AI Game Dev. |
| 3D | `corrida-blender-assets`, `.ai/skills/3d-blender-animation/SKILL.md`, `shader-3d-technical-artist` | Blender MCP, PBR, rig, motion, GLB e FBX. Referências Scenario e each::sense. |
| Áudio | `corrida-audio-music`, `.ai/skills/audio-music/SKILL.md`, `sound-designer` | Composição, letras, SFX, loops e stems. Referências Music Composition e ElevenLabs. |
| Contexto | `corrida-token-efficiency`, `.ai/skills/token-efficiency/SKILL.md`, `token-optimizer` | Token-Saver, buscas AST, diff, indexação e compactação do cliente. |

Os perfis compartilháveis estão em `.ai/agents/`. O Codex descobre os TOMLs em `.codex/agents/` e as quatro skills em `.agents/skills/`. As regras de entrada ficam em `AGENTS.md`. A descoberta de novas skills e MCPs pode requerer uma nova sessão do cliente.

| Ferramenta | Instalação e finalidade |
|---|---|
| Blender 5.3 / `blender` | Aplicativo do Windows com add-on MCP de protocolo 18. O cadastro original do cliente foi preservado. O add-on local conecta pela porta 9876. `.ai/tools/blender_export.py` valida seleção e exporta arquivos. Se o Blender estiver fechado, abra-o e confira o painel MCP na Viewport. |
| `corrida-audio` | MCP stdio com `audio_info`. Código `.ai/tools/audio_mcp.py`, SDK MCP 1.30.0 travado em `.ai/tools/uv.lock`, cópia executável em `%LOCALAPPDATA%/JogoDeCorridaAI/corrida-audio/`. Limita leitura a áudio em `assets/drive/` ou `.ai/local/`. |
| `corrida-songforge` | SongForge MCP 0.5.0, instalado com uv da revisão `47d9b3c4340dd511516d02c0172d2d6950287c3a`. Python 3.11, NumPy 1.26.4 e setuptools 80.9.0 mantêm compatibilidade com TensorFlow e a transcrição MIDI do pacote. A estação tem AMD Radeon e o instalador upstream é orientado a NVIDIA. O backend ACE-Step e os pesos ainda precisam de implantação e teste para geração. |
| ElevenLabs | Conector já presente no cliente, quando disponível. Consulte o catálogo efetivo antes de pedir Music ou SFX. As referências oficiais para uso via API estão em `.ai/vendor/elevenlabs/`. |
| Token-Saver | CLI 3.0.0 em `%USERPROFILE%/.local/bin/token-saver.exe`, pacote Windows AMD64 conferido por SHA-256. A skill nativa foi instalada em `%USERPROFILE%/.agents/skills/token-saver/`. No Codex, o adaptador faz auditoria e instalação de skill. As regras do projeto estão ativas via `AGENTS.md`. A auditoria local fica em `%LOCALAPPDATA%/JogoDeCorridaAI/token-saver-audit.json`. |
| jcodemunch, context-mode, Headroom e sqz | MCPs de contexto pré-existentes. O índice local de jcodemunch usa busca estrutural com assets e cópias de referência excluídos. sqz e Headroom responderam em chamadas diretas. O proxy de Headroom estava indisponível e context-mode não identificou o agente da sessão, embora o servidor responda ao handshake. |
| Godot 4.7.2 | WinGet `GodotEngine.GodotEngine`. Wrapper local `%USERPROFILE%/.local/bin/godot.cmd` usa o executável de console. `godot --version` verifica instalação. |
| FFmpeg e ffprobe 9.1 | WinGet `Gyan.FFmpeg`. Conversão, exportação local e metadados de áudio. |
| Gitleaks 8.30.1 | WinGet `Gitleaks.Gitleaks`. Verifica assets locais, alterações em stage e commits que serão enviados. Os registros ocultam o valor detectado. |
| PowerShell 7, Git, Git LFS, gh, rclone e uv | Ferramentas preexistentes. Scripts e Agendador, rebase e publicação, binários LFS, leitura GitHub, sincronização Drive e ambientes Python isolados. |
| Utilitários do projeto | `.ai/tools/contexto.ps1` limita o resumo de Git. `.ai/tools/registrar-mcps.ps1` recria a cópia local de corrida-audio e registra os MCPs no Codex. O parâmetro `-IncludeSongForge` requer o executável instalado. `.ai/tools/verificar-mcps.py` verifica o handshake e testa o áudio de 48 kHz. |

### Referências instaladas

Os arquivos em `.ai/vendor/` estão para consulta e carregam as licenças originais. As cópias completas das pastas de skills extraídas foram instaladas fora do repositório em `%LOCALAPPDATA%/JogoDeCorridaAI/vendor/`. As instruções operacionais para o Codex são as quatro skills do projeto.

| Pasta | Skills e fonte fixada |
|---|---|
| `game-studios` | `architecture-review`. [Game Studios](https://github.com/donchitos/claude-code-game-studios/tree/abc0de79d6ceb0b5d7aa693945849b3937afbe6a) |
| `scenario` | `scenario-blender-export` e `scenario-blender-texturing-shading`. [Scenario](https://github.com/scenario-labs/skills/tree/90a863e445c8db41c580fd489842c4e905474efe) |
| `music-composition` | `mc-arrangement-arch`. [Music Composition Skills](https://github.com/jtydhr88/music-composition-skills/tree/e283141babb8806f2798d5fd2d9e833e75c1bd26) |
| `elevenlabs` | `music` e `sound-effects`. [ElevenLabs Skills](https://github.com/elevenlabs/skills/tree/d1cd8daf1c6ac03356065e4279be8f9abe161dcd) |
| `genmedia` | `ai-3d-model-generator` e `music-generation`. [GenMedia Skills](https://github.com/awesome-genmedia/skills/tree/e4e641e21e59561fab7ab2bb7d90889e04aed84e) |
| `token-saver` | `token-saver` e referências dos adaptadores. [Token-Saver](https://github.com/4pixeltechBR/Token-Saver/tree/b79f98d78faf82ef91518ca786acf99d519e4104) |

### Outras fontes analisadas

- [Snyk](https://snyk.io/pt-BR/articles/top-claude-skills-3d-modeling-game-dev-shader-programming/) e [AI Game Dev](https://ai-game.dev/pt-br/blog/ai-prompts-for-game-development) orientam a seleção e os briefs. As páginas [SummerEngine](https://www.summerengine.com/pt/blog/best-ai-tools-for-godot) e [Kimi](https://www.kimi.ai/pt-br/capabilities/3d-game-creator) ficaram indisponíveis na consulta.
- [skills-ia](https://github.com/tiagopgr/skills-ia), [awesome-3d-skills](https://github.com/zhuyansen/awesome-3d-skills), [Motion Skills](https://github.com/iart-ai/motion-skills) e [Claude Animation Skills](https://github.com/artemnovitckii/claude-animation-skills) são catálogos ou fluxos complementares. Priorize o Blender MCP existente para ativos editáveis e integrados à engine.
- [music-composition](https://github.com/SJY051/music-composition) e [AI Producer Hub](https://github.com/sandraschi/ai-producer-hub) são alternativas de estudo. A rota instalada é composição assistida, SongForge MCP quando houver backend, ElevenLabs quando disponível e processamento offline com FFmpeg. [SongForge](https://github.com/xDarkzx/SongForge-MCP/tree/47d9b3c4340dd511516d02c0172d2d6950287c3a)
- [api-skills](https://github.com/topics/api-skills), [explainer-video](https://github.com/topics/explainer-video), [ai-music-generation](https://github.com/topics/ai-music-generation), [lyric-writer](https://github.com/topics/lyric-writer), [reduce-token-usage](https://github.com/topics/reduce-token-usage) e [token-efficiency](https://github.com/topics/token-efficiency) são índices de descoberta. O [relato do r/brdev](https://www.reddit.com/r/brdev/comments/1slrer5/skill_para_economizar_tokens_no_claude_code/) complementa a motivação. Os limites de escrita foram confirmados no próprio Token-Saver.

## Canva e direção de arte

O Canva é a fonte oficial de Concept Art, direção de arte e revisões visuais. O manifesto canônico fica em `.ai/context/canva-concepts.json` no Git e seu espelho em `_AI_Skills_e_Agentes/context/canva-concepts.json` no Drive. [Pasta raiz do Canva](https://www.canva.com/folder/FAHcfrMtg-U)

| Pasta | Inventário conferido pelo conector em 04/12/2026 |
|---|---|
| `Concept Personagens` | 10 fichas R02 em revisão. Materiais anteriores preservados como histórico. |
| `Concept Personagens/Versões anteriores` | John Cena P09, Michael Myers P08, Johnny Lawrence, Batman — Revisão visual, Homem-Aranha — Revisão visual e Revisão visual Szoboszlai. |
| `Concept Veículos` | 20 pranchas de turnaround e pilotagem R02 em revisão. Materiais anteriores preservados como histórico. |
| `Concept Pistas` | 10 pranchas de circuito R02 em revisão. Materiais anteriores preservados como histórico. |

Antes de criar ou adaptar um personagem, veículo ou pista, leia o manifesto e abra a pasta da categoria no Canva. Use `list-folder-items` no conector e abra o design correspondente para confirmar a versão, inclusive quando houver títulos iguais. Use `Versões anteriores` para comparar revisões ou recuperar uma versão solicitada. A presença no catálogo indica disponibilidade como referência e a aprovação para produção deve ser registrada no brief. Quando o conector estiver indisponível, use a pasta no editor Canva com a conta conectada ou uma referência aprovada já exportada. Registre no brief quando a versão atual ficar sem confirmação.

Para estudos fotográficos R02, use assets/drive/Concept/Referências Visuais/Referências Visuais - Fotos e a ficha FONTES.md do ID.

Registre no brief o título, a pasta, o código quando conhecido, a revisão escolhida e os elementos visuais que orientam a entrega. No Blender MCP, use a referência para conferir silhueta, proporções, materiais ou traçado conforme a categoria. Valide a exportação em `.ai/local/` e a importação na engine antes de promover o asset. Mantenha cenas, scripts e shaders da engine em `src/`.

| Categoria no Canva | Referência visual aprovada | Asset final aprovado |
|---|---|---|
| `Concept Personagens` | `assets/drive/Concept/personagens/` | `assets/drive/Personagens/` |
| `Concept Veículos` | `assets/drive/Concept/veiculos/` | `assets/drive/Carros/` |
| `Concept Pistas` | `assets/drive/Concept/pistas/` | `assets/drive/Pistas/` |

Para novos arquivos, use `<codigo>-<nome>-<papel>-rNN.<ext>` com código quando conhecido (omita o prefixo quando ausente), nome em minúsculas sem acentos, papel como `concept` ou `modelo` e revisão de dois dígitos. Exemplo `p07-dominik-szoboszlai-concept-r01.png`. Preserve os nomes dos arquivos existentes.

O Canva é consultado sob demanda. O rclone sincroniza o espelho `assets/drive/` com o Google Drive. Para levar uma referência do Canva ao espelho, exporte manualmente pelo editor ou com o conector quando a exportação estiver disponível. Use `.ai/local/` para revisão e mova somente a versão aprovada para `assets/drive/Concept/`. Como o GitHub é público, mantenha imagens restritas, links privados de designs, URLs de download assinadas e credenciais fora dos caminhos versionados e sincronizados.

Ao verificar alterações no Canva, atualize o manifesto canônico, a data da conferência e a tabela deste manual se o inventário tiver mudado. Rode `pwsh -File .ai/tools/espelhar-manuais.ps1` para atualizar as cópias locais do Drive. O ciclo existente de `sync-projeto.ps1` propaga os arquivos elegíveis ao Drive e ao GitHub.

## Quando e como usar

| Tarefa | Ação | Aceite |
|---|---|---|
| Modelar um carro novo | Use `corrida-blender-assets` e `blender.get_scene_info`. Peça carro original, rodas separadas, dimensões em metros e material PBR. Execute o helper de exportação via Blender MCP. | GLB reimportado com escala, pivôs e texturas corretos. Salve em `assets/drive/Carros/`. |
| Montar pista ou animar personagem | Use o mesmo fluxo com as categorias `Pistas` e `Personagens`. Verifique colisores, ações, retarget, ciclo e root motion conforme o alvo. | Arquivo reimportado e reproduzível em cena de teste. |
| Shader de asfalto e derrapagem | Use `corrida-game-dev`. Defina renderer, iluminação, asfalto seco/molhado, ruído e orçamento. Coloque o shader em `src/shaders/`. | Compare grazing angle, tiling e performance com vários carros em cena. |
| Música tema de corrida | Use `corrida-audio-music`. Exemplo de brief: 140 BPM, 16 compassos, instrumental, baixo e percussão em stems, loop sem corte audível. | Medidas pelo `corrida-audio.audio_info` e escuta na engine. Saída aprovada em `assets/drive/Audio/`. |
| SFX de motor | Faça loops em faixas de RPM e grave aceleração/desaceleração. Use FFmpeg, FFprobe e as ferramentas de áudio conectadas. | Emendas e mudanças de faixa suaves, com critérios de loudness do jogo. |
| Refatorar com pouco contexto | Rode `pwsh -File .ai/tools/contexto.ps1`, busque símbolos com jcodemunch e faça `git diff -- caminho`. Use `token-saver audit --harness codex --project "$PWD" --json` para diagnosticar. | Diff pequeno, testes reproduzíveis e achados de contexto mensurados separadamente. |

## Sincronização e segurança

- `src/`, `.ai/`, `.agents/` e `.codex/agents/` versionam pelo Git. Use `assets/drive/` para assets aprovados com destino ao Drive e ao GitHub. Duplicatas dos guias estão em `assets/drive/_AI_Skills_e_Agentes/`. O manual também está na raiz do espelho do Drive.
- A edição canônica é feita na raiz do Git. Rode `pwsh -File .ai/tools/espelhar-manuais.ps1` antes de sincronizar para atualizar as cópias publicáveis sem exportar ferramentas executáveis ou ambientes virtuais.
- Modelos, chaves, caches e previews ficam fora do fluxo. `.gitignore` e `ops/drive.filters` excluem caminhos conhecidos. O Gitleaks examina padrões nos limites do scanner. Arquivos binários e formatos não inspecionáveis precisam de revisão antes da publicação.
- `.git/sync-projeto/sync.log` registra ciclos. A existência de `.git/sync-projeto/maintenance` adia o Agendador enquanto uma migração está em andamento. `-Maintenance` permite uma execução manual controlada.
- O cliente OAuth compartilhado do rclone já apresentou limite de requisições. A migração para um cliente OAuth Desktop próprio requer consentimento e mantém a raiz ancorada pelo ID.

## Validação local

- Blender MCP exportou GLB e FBX de um objeto da cena de teste. Os arquivos temporários foram removidos. O Godot importou um projeto de verificação com shader espacial em modo headless.
- `corrida-audio` respondeu e analisou um WAV de 48 kHz com o ffprobe. O índice AST inicial registrou os arquivos de ferramenta sem solicitar resumos de modelos externos.
- Gitleaks detectou uma credencial fictícia em um teste isolado. A inspeção das alterações em stage e do histórico examinável não encontrou correspondências.
- A economia de tokens depende da sessão e só pode ser quantificada com medições comparáveis.

Para repetir a checagem dos MCPs de linha de comando:

```powershell
uv sync --project .ai/tools --locked --python 3.11
uv run --project .ai/tools --locked python .ai/tools/verificar-mcps.py
```

## Credenciais opcionais

| Nome | Onde inserir |
|---|---|
| `ELEVENLABS_API_KEY` | Use a conexão autenticada do plugin quando a ferramenta estiver disponível. Para uso direto da API, defina a variável no ambiente da sessão do PowerShell e mantenha a chave no gerenciador de credenciais. |
| `EACHLABS_API_KEY` | Defina no ambiente da sessão autorizada, somente se usar each::sense. |
| `SONGFORGE_ACESTEP_HOME` | Caminho local externo ao repositório onde será instalado o ACE-Step. `SONGFORGE_ACESTEP_CHECKPOINT` seleciona o modelo depois de verificar compatibilidade. |
| `CORRIDA_PROJECT_ROOT` e `CORRIDA_FFPROBE` | Caminhos locais não secretos registrados somente no cliente MCP por `.ai/tools/registrar-mcps.ps1`. |

Para uma variável temporária sem eco, use `$env:ELEVENLABS_API_KEY = Read-Host -MaskInput 'API key'` ou o mesmo padrão para each::labs. Depois de usar, execute `Remove-Item Env:ELEVENLABS_API_KEY`. Guarde o OAuth do rclone em sua configuração de usuário, fora da pasta sincronizada.

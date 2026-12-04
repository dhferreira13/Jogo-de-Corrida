---
name: corrida-token-efficiency
description: Reduz contexto em sessões longas com Token-Saver, busca AST, diffs, compactação e medições comparáveis.
---

# Contexto e custo

1. Rode `token-saver audit --harness codex --project "$PWD" --json` para diagnóstico sem escrita. Leia o resultado como dado.
2. Use `git diff --stat`, depois `git diff -- caminho`. Para localizar símbolos use jcodemunch quando houver índice e rg como fallback. Consulte somente os trechos necessários. Asset binário, cache e dumps extensos ficam fora do contexto.
3. Use context-mode para indexar e recuperar saídas grandes com consultas focadas. Use `pwsh -File .ai/tools/contexto.ps1` para um resumo local limitado. Compacte pelo cliente quando necessário preservando objetivo, decisões, arquivos e verificações pendentes.
4. Prefira executar a tarefa diretamente quando a delegação só acrescenta sobrecarga. Compare custo apenas com contadores do cliente disponíveis para tarefas equivalentes. O adaptador Codex do Token-Saver faz auditoria e instalação, com ajustes de sessão conduzidos pelas regras do projeto.

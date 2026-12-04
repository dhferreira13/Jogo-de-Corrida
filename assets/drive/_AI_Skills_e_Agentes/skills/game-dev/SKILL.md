---
name: corrida-game-dev
description: Arquitetura, física, HUD, shaders e pipelines Godot de um jogo de corrida. Use para projetar, implementar ou provar uma mecânica, shader ou fluxo de importação.
---

# Game Dev

Antes de criar ou adaptar personagens, veículos ou pistas, consulte `.ai/context/canva-concepts.json` e a pasta correspondente no Canva. Registre no brief a versão visual escolhida e siga a seção Canva e direção de arte do manual para nomes e destinos.

1. Inspecione `src/` e confirme engine, versão, renderer, alvo de FPS e cena de teste. A instalação de Godot disponibiliza a ferramenta para prototipagem. A escolha de engine depende da tarefa.
2. Formule um brief com comportamento do jogador, entrada, referência, restrições e critério verificável. Separe simulação, input, câmera, HUD e áudio. Fixe unidades e passo de física antes de ajustar aderência, derrapagem e recuperação.
3. Shaders Godot vão em `src/shaders/`. Em asfalto, implemente normal e roughness antes de ruído adicional. Compare seco/molhado, ângulo rasante e repetição a distância. Para marcas de pneu, limite o número de segmentos e teste saturação com vários carros.
4. Valide importação com `godot --headless --path src --editor --import --quit` quando `src/project.godot` existir. Execute a cena de teste no renderer alvo e registre tempo de quadro, falso positivo e preset.
5. Use referências pontuais. Game Studios fornece arquitetura e papéis de equipe. AI Game Dev fornece a estrutura de objetivo, referência e aceite.

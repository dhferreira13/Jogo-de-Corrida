---
name: corrida-blender-assets
description: Modela carros, pistas e personagens pelo Blender MCP existente, com rig, materiais PBR, animação e exportação GLB ou FBX.
---

# Assets no Blender MCP

Antes de criar ou adaptar personagens, veículos ou pistas, consulte `.ai/context/canva-concepts.json` e a pasta correspondente no Canva. Registre no brief a versão visual escolhida e siga a seção Canva e direção de arte do manual para nomes e destinos.

1. Acione `blender.get_scene_info` conforme o catálogo da sessão. Para editar, use a ferramenta existente de execução de código Blender. Confira a cena, a coleção e o projeto ativo antes de mutações. Use coleção de trabalho dedicada, nomes prefixados e caminhos absolutos construídos com `pathlib`.
2. Carros: origem do chassi, quatro pivôs coerentes, eixos convencionados com a engine, rodas independentes, UVs e colisão simplificada. Para pista: curvas, largura, grid, barreiras e colisão. Para personagens: armature, pesos normalizados, deformação em poses extremas e ações explícitas.
3. Trabalhe em metros. Faça blockout, checagem de geometria, UV/PBR, LOD, pivôs e teste de playback. Materiais procedurais precisam de bake quando quedas de compatibilidade no importador impedirem o resultado esperado.
4. Valide seleção e exporte primeiro para `.ai/local/`. Use `bpy.ops.export_scene.gltf(export_format='GLB', use_selection=True, filepath=...)` ou `bpy.ops.export_scene.fbx(use_selection=True, filepath=...)`. Confirme que o exportador retornou FINISHED e que o arquivo existe. Reimporte em cena descartável para conferir unidades, eixos, animações e dependências.
5. Salve a versão aprovada em `assets/drive/Carros/`, `assets/drive/Pistas/` ou `assets/drive/Personagens/`. Use o formato e nome combinados com a engine e evite sobrescrever o arquivo mestre do artista.
6. Para geração 3D/AR externa, a referência each::labs usa `EACHLABS_API_KEY`. Confirme licença, orçamento e envio de referências. Para motion importado, ajuste FPS, root motion, pose de referência e mapeamento ósseo antes do bake.

Para exportar pelo Blender MCP, passe ao executor Python o caminho absoluto de
`.ai/tools/blender_export.py` calculado na raiz do projeto.

```python
from runpy import run_path

export = run_path(caminho_absoluto_do_script)["export_selected"]
print(export("Carros", "prototipo_gt", "glb"))
# Depois da aprovação, export("Carros", "prototipo_gt", "glb", publish=True)
```

"""Exporta a seleção atual do Blender a partir do MCP existente."""
from pathlib import Path
import re

import bpy


ROOT = Path(__file__).resolve().parents[2]
CATEGORIES = {"Carros", "Pistas", "Personagens"}


def export_selected(category: str, name: str, extension: str = "glb", publish: bool = False) -> str:
    if category not in CATEGORIES or extension not in {"glb", "fbx"}:
        raise ValueError("Use Carros, Pistas ou Personagens e extensão glb ou fbx.")
    if not re.fullmatch(r"[a-z][a-z0-9_-]{0,79}", name) or re.fullmatch(
        r"con|prn|aux|nul|com[1-9]|lpt[1-9]", name
    ):
        raise ValueError("Informe um nome de ativo válido em minúsculas.")
    if bpy.context.mode != "OBJECT" or not bpy.context.selected_objects:
        raise RuntimeError("Selecione os objetos do ativo em Object Mode.")

    base = ROOT / ("assets/drive" if publish else ".ai/local")
    folder = (base / category).resolve()
    if not folder.is_relative_to(base) or not folder.is_relative_to(ROOT):
        raise ValueError("Destino fora da pasta de exportação.")
    folder.mkdir(parents=True, exist_ok=True)
    output = folder / f"{name}.{extension}"
    if output.exists() or output.is_symlink():
        raise FileExistsError(output)

    if extension == "glb":
        status = bpy.ops.export_scene.gltf(
            filepath=str(output), export_format="GLB", use_selection=True,
        )
    else:
        status = bpy.ops.export_scene.fbx(filepath=str(output), use_selection=True)
    if "FINISHED" not in status or not output.is_file() or not output.stat().st_size:
        raise RuntimeError("O exportador não gerou um arquivo válido.")
    return str(output)

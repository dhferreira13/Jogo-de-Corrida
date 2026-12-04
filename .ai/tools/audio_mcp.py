"""Análise de áudio local do projeto via MCP."""
import json
import os
from pathlib import Path
import shutil
import subprocess

from mcp.server.fastmcp import FastMCP

ROOT = Path(os.environ.get("CORRIDA_PROJECT_ROOT") or Path(__file__).resolve().parents[2]).resolve()
SAFE_ROOTS = tuple((ROOT / base).resolve() for base in ("assets/drive", ".ai/local"))
AUDIO_EXTENSIONS = {".wav", ".flac", ".mp3", ".ogg", ".opus", ".m4a", ".aiff"}
server = FastMCP("corrida-audio")


@server.tool()
def audio_info(relative_path: str) -> dict:
    """Lê metadados de um arquivo de áudio em assets/drive ou .ai/local."""
    candidate = Path(relative_path)
    if candidate.is_absolute() or candidate.drive:
        raise ValueError("Informe um caminho relativo ao projeto.")
    path = (ROOT / candidate).resolve(strict=True)
    if not path.is_file() or path.suffix.lower() not in AUDIO_EXTENSIONS:
        raise ValueError("Informe um arquivo de áudio suportado.")
    if not any(path.is_relative_to(base) for base in SAFE_ROOTS):
        raise ValueError("O áudio deve estar em assets/drive ou .ai/local.")
    ffprobe = os.environ.get("CORRIDA_FFPROBE") or shutil.which("ffprobe")
    if not ffprobe:
        raise RuntimeError("ffprobe ausente no PATH.")
    result = subprocess.run(
        [
            ffprobe, "-v", "error", "-protocol_whitelist", "file", "-select_streams", "a:0",
            "-show_entries", "stream=codec_name,sample_rate,channels:format=duration",
            "-of", "json", str(path),
        ],
        check=True, capture_output=True, encoding="utf-8", timeout=15,
    )
    return json.loads(result.stdout)


if __name__ == "__main__":
    server.run(transport="stdio")

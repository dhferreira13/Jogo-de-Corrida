"""Testa MCPs registrados sem imprimir a configuração do cliente."""
import asyncio
from pathlib import Path
import sys
import tomllib
import wave

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


ROOT = Path(__file__).resolve().parents[2]
NAMES = ("corrida-audio", "corrida-songforge", "jcodemunch", "context-mode", "sqz", "headroom")


async def check(name, entry):
    params = StdioServerParameters(
        command=entry["command"], args=entry.get("args", []),
        env=entry.get("env"), cwd=entry.get("cwd", ROOT),
    )
    async with asyncio.timeout(120 if name == "corrida-songforge" else 45):
        async with stdio_client(params) as (read, write):
            async with ClientSession(read, write) as client:
                await client.initialize()
                tools = await client.list_tools()
                if not tools.tools:
                    raise RuntimeError("Catálogo vazio.")
                if name == "corrida-audio":
                    relative = ".ai/local/verificacao-mcp.wav"
                    fixture = ROOT / relative
                    fixture.parent.mkdir(exist_ok=True)
                    if fixture.exists():
                        raise FileExistsError(fixture)
                    try:
                        with wave.open(str(fixture), "wb") as audio:
                            audio.setparams((1, 2, 48000, 0, "NONE", "not compressed"))
                            audio.writeframes(b"\x00" * 9600)
                        result = await client.call_tool("audio_info", {"relative_path": relative})
                        if result.isError or "48000" not in str(result.structuredContent or result.content):
                            raise RuntimeError(f"O ffprobe não confirmou 48 kHz: {result.content}")
                    finally:
                        fixture.unlink(missing_ok=True)
                print(f"{name}: handshake e {len(tools.tools)} ferramentas")


async def main(names):
    with (Path.home() / ".codex/config.toml").open("rb") as config:
        servers = tomllib.load(config)["mcp_servers"]
    results = await asyncio.gather(
        *(check(name, servers[name]) for name in names), return_exceptions=True
    )
    for name, result in zip(names, results):
        if isinstance(result, BaseException):
            print(f"{name}: falha no teste ({result!r})", file=sys.stderr)
    return int(any(isinstance(result, BaseException) for result in results))


if __name__ == "__main__":
    requested = sys.argv[1:] or list(NAMES)
    if any(name not in NAMES for name in requested):
        raise SystemExit("Informe somente nomes do inventário de MCPs.")
    raise SystemExit(asyncio.run(main(requested)))

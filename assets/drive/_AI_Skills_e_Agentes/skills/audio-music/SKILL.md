---
name: corrida-audio-music
description: Compõe e valida trilha de corrida, letras, loops, stems, SFX de motor e áudio adaptativo para engine.
---

# Trilha e SFX

1. Defina BPM, tonalidade, duração, grade de compassos, ponto de loop e camadas de intensidade. Para SFX de motor, planeje rotações e cargas com camadas de marcha lenta, aceleração e desaceleração. Para voz ou letras, mantenha originalidade e defina idioma, métrica e refrão.
2. Use SongForge para geração local apenas após confirmar backend ACE-Step disponível. Use o conector ElevenLabs Music ou Sound Effects quando geração externa estiver autorizada e o catálogo da sessão oferecer a ferramenta. Para edição local, use FFmpeg.
3. Inspecione saída com `corrida-audio.audio_info`. Para ouvir em comparação, exporte previews para `.ai/local/`. Use 48 kHz como ponto de partida de jogo. Confira seam de loop no editor ou na engine, picos, canais, duração e compatibilidade dos stems.
4. Implemente transições musicais em múltiplos do compasso e crossfade dos loops do motor com histerese. Registre no brief BPM, escala, fontes, licença, formatos, parâmetros e níveis. Coloque mídia aprovada em `assets/drive/Audio/` e integração de runtime em `src/`.
5. Caminho local para análise: `ffprobe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate,channels:format=duration -of json arquivo.wav`.

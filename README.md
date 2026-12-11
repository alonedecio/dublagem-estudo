# Dublagem de estudo (EN → pt-BR) com pyVideoTrans

Fluxo 100% local/gratuito, **sem clonagem de voz** e sem APIs pagas:
Faster-Whisper (transcrição) → M2M100 (tradução) → Edge-TTS (voz pt-BR; usa a internet).
Usa a CLI do [pyVideoTrans](https://github.com/jianchang512/pyvideotrans) (GPL-3.0), clonado em `vendor/` (não versionado).

## Uso
```bash
scripts/setup.sh                       # uma vez
scripts/dublar.sh aula01.mp4 120       # teste: primeiros 120 s (cópia; o original não muda)
scripts/dublar.sh aula01.mp4           # vídeo completo, depois de conferir o teste
MODELO=medium VOZ=pt-BR-AntonioNeural scripts/dublar.sh aula01.mp4 120
```
Requisitos: ffmpeg, git, uv. Python 3.10 é baixado pelo uv. Sem GPU é lento; com GPU use `CUDA=1`.

## Notas
- Use apenas vídeos que você pode legitimamente copiar/processar para estudo pessoal.
  Este projeto não remove DRM nem baixa de plataformas que o usem.
- Mídia, legendas e saídas ficam fora do git (`.gitignore`).
- Trocar a voz: `uv run cli.py --list providers` e a lista de vozes do Edge-TTS (`pt-BR-*Neural`).

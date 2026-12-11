#!/usr/bin/env bash
# Instala o pyVideoTrans em vendor/ e remove o chatterbox-tts (TTS com clonagem de voz,
# desnecessário aqui e baixado de um tarball externo que costuma falhar).
set -euo pipefail
cd "$(dirname "$0")/.."
[ -d vendor/pyvideotrans ] || git clone --depth 1 https://github.com/jianchang512/pyvideotrans vendor/pyvideotrans
cd vendor/pyvideotrans
sed -i '/chatterbox/d' pyproject.toml
uv sync
uv pip install yt-dlp
echo "OK. Confira os canais com: (cd vendor/pyvideotrans && uv run cli.py --list providers)"

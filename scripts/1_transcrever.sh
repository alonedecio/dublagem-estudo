#!/usr/bin/env bash
# Etapa 1 (noite, sem supervisão): transcreve o vídeo -> saida/NOME/en.srt
# Uso: scripts/1_transcrever.sh VIDEO.mp4 [idioma=en]   (MODELO=small|medium, CUDA=1)
# NÃO TESTADO isoladamente (o fluxo testado foi o vtv, que gera o mesmo en.srt).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="$(realpath "${1:?uso: 1_transcrever.sh VIDEO.mp4 [idioma]}")"; IDIOMA="${2:-en}"
NOME="$(basename "${VIDEO%.*}")"; SAIDA="$ROOT/saida/$NOME"; mkdir -p "$SAIDA"
cd "$ROOT/vendor/pyvideotrans"
uv run cli.py --task stt --name "$VIDEO" --recogn_type 0 --model_name "${MODELO:-small}" \
  --detect_language "$IDIOMA" ${CUDA:+--cuda} --output-dir "$SAIDA"
echo "Transcrição em: $SAIDA (procure o .srt)"

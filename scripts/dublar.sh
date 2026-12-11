#!/usr/bin/env bash
# Uso: scripts/dublar.sh VIDEO.mp4 [SEGUNDOS_DE_TESTE] [en]
#   Com SEGUNDOS_DE_TESTE (ex.: 120) corta uma COPIA com os primeiros N segundos.
#   O vídeo original nunca é alterado. Sem esse argumento (ou 0) processa o vídeo inteiro.
# Variáveis: MODELO (padrão small), VOZ (padrão pt-BR-ThalitaMultilingualNeural), CUDA=1 para GPU.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="$(realpath "${1:?uso: dublar.sh VIDEO.mp4 [segundos] [idioma_origem]}")"
SEG="${2:-0}"; ORIGEM="${3:-en}"
MODELO="${MODELO:-small}"; VOZ="${VOZ:-pt-BR-ThalitaMultilingualNeural}"
NOME="$(basename "${VIDEO%.*}")"
SAIDA="$ROOT/saida/$NOME"; mkdir -p "$SAIDA"
ENTRADA="$VIDEO"
if [ "$SEG" != "0" ]; then
  ENTRADA="$SAIDA/${NOME}_teste_${SEG}s.mp4"
  ffmpeg -y -v error -i "$VIDEO" -t "$SEG" -c:v libx264 -c:a aac "$ENTRADA"
fi
cd "$ROOT/vendor/pyvideotrans"
# 0=faster-whisper (local) | translate 2=M2M100 (local) | tts 0=Edge-TTS (sem clonagem)
uv run cli.py --task vtv --name "$ENTRADA" \
  --recogn_type 0 --model_name "$MODELO" \
  --translate_type 2 \
  --tts_type 0 --voice_role "$VOZ" --voice_autorate \
  --source_language_code "$ORIGEM" --target_language_code pt-br \
  --subtitle_type 0 ${CUDA:+--cuda} \
  --output-dir "$SAIDA" --no-clear-cache
echo "Resultado em: $SAIDA"

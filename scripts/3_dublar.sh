#!/usr/bin/env bash
# Etapa 3 (noite, sem supervisão): voz + montagem do MP4 SEM legenda gravada.
# Pré-requisito: traducao/NOME/pt-br.srt (feito pelo Claude, mesmos tempos do en.srt).
# Uso: scripts/3_dublar.sh VIDEO.mp4 [edge|clone]
#   edge  = Edge-TTS pt-BR-ThalitaMultilingualNeural (testado; preferida pelo dono sobre a Francisca)
#   clone = Qwen3-TTS 0.6B clonando a voz de vendor/pyvideotrans/f5-tts/locutor.wav (teste em andamento)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="$(realpath "${1:?uso: 3_dublar.sh VIDEO.mp4 [edge|clone]}")"; MODO="${2:-edge}"
NOME="$(basename "${VIDEO%.*}")"; SRT="$ROOT/traducao/$NOME/pt-br.srt"; OUT="$ROOT/saida/$NOME/tts_$MODO"
[ -f "$SRT" ] || { echo "Falta $SRT"; exit 1; }
cd "$ROOT/vendor/pyvideotrans"
if [ "$MODO" = clone ]; then TTS=(--tts_type 4 --voice_role locutor.wav); else TTS=(--tts_type 0 --voice_role pt-BR-ThalitaMultilingualNeural); fi
# --target_language_code é obrigatório: sem ele a tarefa tts quebra com "unhashable type: 'dict'"
uv run cli.py --task tts --name "$SRT" --target_language_code pt-br "${TTS[@]}" --voice_autorate --output-dir "$OUT"
DUR="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$VIDEO")"
ffmpeg -y -v error -i "$VIDEO" -i "$OUT/pt-br.wav" -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 128k -t "$DUR" \
  "$ROOT/saida/$NOME/${NOME}_dublado.mp4"
echo "Pronto: $ROOT/saida/$NOME/${NOME}_dublado.mp4"

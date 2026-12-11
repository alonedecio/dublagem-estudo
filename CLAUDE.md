# Dublagem de estudo EN -> pt-BR (instruções para o Claude)

Objetivo: dublar cursos em inglês do dono do repositório, só para estudo pessoal. Resultado = MP4 dublado,
sem legenda gravada. Sem APIs pagas. Voz: Edge-TTS (padrão) ou clone local (Qwen3-TTS) se o dono pedir.
Use só arquivos que o dono pode legitimamente processar; NÃO ajudar a remover DRM (ex.: app offline da Udemy).
Não publicar/compartilhar vídeo com voz clonada de pessoa real.

## Fluxo em 3 etapas
1. `scripts/1_transcrever.sh VIDEO` -> `saida/NOME/en.srt` (Faster-Whisper; pesado, roda sem supervisão).
2. **Claude traduz** (aulas completas): `python3 -I scripts/frases.py prep en.srt frases.tsv` une os trechos em frases
   (id, início, fim, texto); traduzir o TSV em blocos de ~110 frases (arquivos `pt_00N.tsv` = `id<TAB>texto_pt`;
   texto `-` funde um fragmento curto à frase seguinte); `frases.py build frases.tsv pt.tsv pt-br.srt` remonta o SRT
   com tempos exatos. Salvar em `traducao/NOME/pt-br.srt` onde NOME = nome do arquivo de vídeo sem extensão.
   Antes de gerar a voz, conferir caracteres/segundo: média medida ~11 cps; evitar >17 cps.
   (Trechos curtos de teste: traduzir à mão mantendo os MESMOS tempos.) Pedir ao dono 1 parágrafo de contexto do curso. Corrigir erros do Whisper pelo contexto,
   tom falado/informal, termos técnicos em inglês mantidos (Babel, ESLint, npm...), frases curtas
   (português é mais longo que inglês; a voz será acelerada para caber). Trechos duvidosos: avisar o dono.
   **Traduzir por FRASE COMPLETA, não por trecho de legenda:** unir trechos que formam uma frase, traduzir de forma
   enxuta e redistribuir os tempos (início/fim dentro dos trechos originais). Isso melhorou muito a entonação do TTS
   (v3 aprovada pelo dono; trechos de legenda cortados no meio davam voz picada e monótona).
   A tradução automática do M2M100 foi testada e é ruim demais; não usar.
3. `scripts/3_dublar.sh VIDEO [edge|clone]` -> `saida/NOME/NOME_dublado.mp4`.
Testes rápidos: `scripts/dublar.sh VIDEO 120` (vtv completo, só p/ conferir; usa M2M100 -> só serve p/ medir o pipeline).
O original nunca é alterado; conferir sha256 antes/depois.

## Armadilhas já descobertas (rede em nuvem com allowlist)
- Python do projeto é 3.10 exato; `uv sync` baixa sozinho.
- `uv sync` falha por `chatterbox-tts` (tarball do GitHub bloqueado): `setup.sh` remove essas linhas do pyproject.
- Hosts liberados no ambiente: huggingface.co, cdn-lfs.huggingface.co, cas-bridge.xethub.hf.co,
  cas-server.xethub.hf.co, us.aws.cdn.hf.co, speech.platform.bing.com, download.pytorch.org,
  download-r2.pytorch.org, drive.google.com, drive.usercontent.google.com (YouTube não funciona: bot check).
- Conector do Drive só baixa até 10 MB. Arquivos grandes: dono compartilha "qualquer pessoa com o link" e baixa-se com
  `curl -L "https://drive.usercontent.google.com/download?id=ID&export=download&confirm=t"`.
- Tarefa `tts` da CLI exige `--target_language_code pt-br` (senão: "unhashable type: 'dict'").
- Clone de voz: colocar ~20 s limpos da fala do locutor (mono 24 kHz) em `vendor/pyvideotrans/f5-tts/locutor.wav`
  e usar `--tts_type 4 --voice_role locutor.wav`. Modelos Qwen3-TTS-12Hz-0.6B-Base e -CustomVoice em
  `vendor/pyvideotrans/models/` (2,4 GB cada, via huggingface_hub.snapshot_download).
- Whisper `small` baixar com snapshot_download em `vendor/pyvideotrans/models/models--Systran--faster-whisper-small`.
- Sem GPU a CPU é lenta (clone de voz principalmente). Não afirmar tempos que não foram medidos.

## Nunca versionar
Vídeos, áudios, legendas, amostras de voz e saídas (ver .gitignore). Não apagar o original do Drive sem o dono
conferir; subir o dublado ao lado.

## Decisões do dono
- Voz padrão: `pt-BR-ThalitaMultilingualNeural` (preferida à Francisca). Clone de voz descartado para a parte 1 do curso
  da Lauren Tan (SpaceX): em CPU leva ~11x o tempo do áudio (medido em 11 de 22 trechos) e o ganho é só estético.
  Para outras aulas usar Edge-TTS por padrão; só clonar se o dono pedir de novo.

## Medidas (4 CPUs, sem GPU)
- Whisper `small` em aula de 55 min: ~36 min. Edge-TTS (425 trechos) + montagem: ~5,7 min.
- Clone Qwen3-TTS 0,6B: ~24 min para ~2 min de fala (~12x o tempo do áudio).
- Vídeo VP9 em MP4 funciona com `-c:v copy`, mas pode não tocar no Windows Media Player; para unir partes, reencodar em H.264.

## Antes de traduzir uma "parte 2" (lição aprendida)
Conferir se não é duplicata: transcrever ~45 s do mesmo minuto (ex.: 36:00) nos arquivos e comparar. Na aula da Lauren Tan,
"Part 2" tinha a mesma palestra da "Part 1" (mesmo conteúdo, tempos e palavras ligeiramente diferentes). O dono decidiu
manter só a parte 1. Também: `aula.mp4` (480p) e `parte1_hd.mp4` têm o mesmo áudio (conferido), então a tradução vale para o HD.
Nomes incertos do Whisper nessa aula: "GrockBot" (app) e "Grok 4.6" (modelo); trecho do npm no início é interpretação.
Entrega: Drive via conector só aceita ~7 MB; usar SendUserFile (limite 500 MiB) com H.264 1080p -crf 27 -maxrate 1400k (~174 MB / 55 min).

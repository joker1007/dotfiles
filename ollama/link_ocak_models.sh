#!/usr/bin/env bash
# ollama のモデルの GGUF を ~/models/ollama にリンクし、ocakd から読めるようにする。
# モデル名がリンク名 (ocak のモデル ID) になるので、opencode.json の modelID と揃える。
# blob を読むには ollama グループに入っている必要がある。
set -euo pipefail

dest="${OCAK_OLLAMA_MODELS_DIR:-$HOME/models/ollama}"

# <ocak のモデル ID> <ollama のモデル>
models=(
  "gemma4-26b gemma4:26b"
  "Gemma4-26B-A4B-QAT-Uncensored-HauhauCS-Balanced-Q4_K_M hf.co/HauhauCS/Gemma4-26B-A4B-QAT-Uncensored-HauhauCS-Balanced-MTP:Q4_K_M"
  "Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-Q4_K_M hf.co/llmfan46/Qwen3.6-35B-A3B-uncensored-heretic-Native-MTP-Preserved-GGUF:Q4_K_M"
  "Qwen3.8-27B-Heretic-Q3_K_M-multilingual hf.co/Cdfee/Qwen3.8-27B-Heretic-Abliterated-Uncensored-GGUF:Q3_K_M-multilingual"
)

mkdir -p "$dest"
for entry in "${models[@]}"; do
  read -r id model <<<"$entry"
  # 最初の FROM が本体の GGUF (2 つ目以降は mmproj など)
  if ! blob=$(ollama show --modelfile "$model" 2>/dev/null | awk '/^FROM /{print $2; exit}') || [[ -z $blob ]]; then
    echo "skip: $model is not in ollama" >&2
    continue
  fi
  ln -sfn "$blob" "$dest/$id.gguf"
  echo "$id.gguf -> $blob"
done

# 消えた blob を指すリンクを片付ける
for link in "$dest"/*.gguf; do
  if [[ -L $link && ! -e $link ]]; then
    rm "$link"
    echo "removed dangling link: $link"
  fi
done

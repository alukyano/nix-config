#!/usr/bin/env bash
# seppia serve — Hermes3.6-35B-A3B "Genesis" on RTX 5050 8 GB (device 2)
#
# Model:    Seppia Q4_K requant of Q8_K_P (BF16 token_embd, Q6_K attn_qkv/output,
#           Q4_K experts) — 256K native context, no MTP block
# Vision:   mmproj Q8_0, dynamic mode (loaded on demand)
# Memory:   seal2 KV, embed-host pinned, elastic MoE (13/40 layers VRAM,
#           rest pinned host RAM), kv-grow on, vram-reserve off
# Quant:    kv=seal2 only — dense stays Q6_K (no int4 repack). The repack was
#           only needed to fit the DFlash2 drafter; the drafter is dropped for
#           the cleanest decode speed on the 8 GB card.
set -euo pipefail

GGUF=${GGUF:-/home/alukyano/GGUF}
MODEL=$GGUF/Hermes3.6-35B-A3B-Uncensored-Genesis-Final-Seppia-Q4_K.gguf
MMPROJ=$GGUF/mmproj-Qwen3.6-35B-A3B-Q8_0.gguf

DEVICE=${DEVICE:-2}
PORT=${PORT:-8003}
CTX=${CTX:-262144}

for f in "$MODEL" "$MMPROJ"; do
  [ -f "$f" ] || { echo "seppia.sh: missing $f" >&2; exit 1; }
done

exec seppia serve "$MODEL" \
  --device "$DEVICE" \
  --ctx "$CTX" \
  --vision-path "$MMPROJ" \
  --vision dynamic \
  --quant kv=seal2 \
  --embed-host on \
  --kv-grow on \
  --vram-reserve off \
  --kv-disk auto \
  --port "$PORT"
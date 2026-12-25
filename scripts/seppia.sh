#!/usr/bin/env bash
# seppia serve — Hermes3.6-35B-A3B "Genesis" on RTX 5050 8 GB (device 2)
#
# Model:    Seppia Q4_K requant of Q8_K_P (BF16 token_embd, Q6_K attn_qkv/output,
#           Q4_K experts) — 256K native context, no MTP block
# Drafter:  DFlash2 Q8_0 (selector_rank 256, matches base) — speculative decode,
#           ~1.37 accepted tokens/round, ~51 tok/s vs ~39 without a drafter
# Vision:   mmproj Q8_0, dynamic mode (loaded on demand)
# Memory:   seal2 KV, embed-host pinned, elastic MoE (12/40 layers VRAM,
#           rest pinned host RAM), kv-grow on, vram-reserve 96mb
# Quant:    kv=seal2 + drafter=int4 — dense stays Q6_K; the drafter repack flips
#           expert_backing to pinned_ram. vram-reserve 96mb leaves ~184 MiB
#           runtime headroom (reserve=0 leaves ~6 MiB; 160mb+ fails the 256K
#           KV-reclaim gate).
# Scratch:  the prefill scratch Arena is allocated lazily and grows with the
#           prefill chunk. The planner budgets a fixed 128 MiB prefill peak
#           (max(128MiB, chunk*hidden*32)), but the measured runtime scratch
#           scales with the chunk; on this 8 GB card a 2048-token chunk's
#           regrowth outgrows the ~50-180 MiB free window and OOMs at
#           arena.cpp:33. Capping the chunk at 512 keeps it inside the window.
#           Also needs the prefill-scratch arena patch so regrowth cudaMallocs
#           only the delta of free VRAM (resize releases the old arena first).
set -euo pipefail

GGUF=${GGUF:-/home/alukyano/GGUF}
MODEL=$GGUF/Hermes3.6-35B-A3B-Uncensored-Genesis-Final-Seppia-Q4_K.gguf
DRAFTER=$GGUF/Qwen3.6-35B-A3B-DFlash2-Q8_0.gguf
MMPROJ=$GGUF/mmproj-Qwen3.6-35B-A3B-Q8_0.gguf

DEVICE=${DEVICE:-2}
PORT=${PORT:-8003}
CTX=${CTX:-262144}
PREFILL_CHUNK=${PREFILL_CHUNK:-512}

for f in "$MODEL" "$DRAFTER" "$MMPROJ"; do
  [ -f "$f" ] || { echo "seppia.sh: missing $f" >&2; exit 1; }
done

exec seppia serve "$MODEL" \
  --device "$DEVICE" \
  --ctx "$CTX" \
  --prefill-chunk "$PREFILL_CHUNK" \
  --drafter dflash2 \
  --drafter-path "$DRAFTER" \
  --vision-path "$MMPROJ" \
  --vision dynamic \
  --quant kv=seal2,drafter=int4 \
  --embed-host on \
  --kv-grow on \
  --vram-reserve 96mb \
  --kv-disk auto \
  --port "$PORT"

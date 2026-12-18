#!/usr/bin/env bash
# İmaj boyutlarını ve konteynerin /health'e cevap verme süresini ölçer.
# Kullanım: bash ders-04-docker/olcum.sh [imaj:tag ...]
set -euo pipefail
IMAGES=("${@:-gorev-api:tek-asama gorev-api:multi}")
read -r -a IMAGES <<< "${IMAGES[*]}"

printf "%-25s %10s %12s\n" "IMAJ" "BOYUT" "HAZIR (sn)"
for img in "${IMAGES[@]}"; do
  size=$(docker image inspect "$img" --format '{{.Size}}' | awk '{printf "%.0f MB", $1/1024/1024}')
  start=$(date +%s.%N)
  cid=$(docker run -d -p 18000:8000 "$img")
  until curl -sf http://localhost:18000/health >/dev/null; do sleep 0.1; done
  end=$(date +%s.%N)
  docker rm -f "$cid" >/dev/null
  printf "%-25s %10s %12.2f\n" "$img" "$size" "$(echo "$end - $start" | bc)"
done

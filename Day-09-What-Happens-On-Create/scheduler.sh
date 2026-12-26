#!/usr/bin/env bash
# scheduler.sh: a tiny "kube-scheduler".
# Finds pods with no node and gives each one to the node with the fewest pods.
source ./common.sh
NODES="worker-1 worker-2"
while true; do
  for key in $(e get /registry/pods/ --prefix --keys-only); do
    [ "$(e get "$key" --print-value-only)" = "node=" ] || continue
    best=""; min=999
    for n in $NODES; do
      c=$(e get /registry/pods/ --prefix --print-value-only | grep -c "node=$n$" || true)
      if [ "$c" -lt "$min" ]; then best=$n; min=$c; fi
    done
    e put "$key" "node=$best" >/dev/null
    echo "scheduler: ${key##*/} -> $best"
  done
  sleep 2
done

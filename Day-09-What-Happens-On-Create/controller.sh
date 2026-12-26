#!/usr/bin/env bash
# controller.sh: a tiny "ReplicaSet controller".
# Watches deployments in etcd and makes sure each has the right number of pods.
source ./common.sh
while true; do
  for key in $(e get /registry/deployments/ --prefix --keys-only); do
    name=${key##*/}
    want=$(e get "$key" --print-value-only)
    have=$(e get /registry/pods/$name- --prefix --keys-only | grep -c . || true)
    while [ "$have" -lt "$want" ]; do
      pod=$name-$(head -c 3 /dev/urandom | od -An -tx1 | tr -d ' \n')
      e put /registry/pods/$pod "node=" >/dev/null
      echo "controller: $name wants $want, has $have: created pod $pod"
      have=$((have+1))
    done
    while [ "$have" -gt "$want" ]; do
      pod=$(e get /registry/pods/$name- --prefix --keys-only | grep . | tail -1)
      e del "$pod" >/dev/null
      echo "controller: $name wants $want, has $have: deleted ${pod##*/}"
      have=$((have-1))
    done
  done
  sleep 2
done

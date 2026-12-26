#!/usr/bin/env bash
# keep-desired.sh: a tiny "controller" (Day 7, CKA 2026 course).
# Desired state lives in desired.txt. Every 2 seconds we compare it with
# what is actually running and fix the difference. Stop with Ctrl+C.
[ -f desired.txt ] || echo 3 | tee desired.txt
while true; do
  desired=$(cat desired.txt)
  running=$(docker ps -q --filter "label=app=web" | wc -l)
  if [ "$running" -lt "$desired" ]; then
    echo "$(date +%T) running=$running desired=$desired: starting one"
    docker run -d --label app=web nginx:1.29 | cut -c1-12
  elif [ "$running" -gt "$desired" ]; then
    echo "$(date +%T) running=$running desired=$desired: removing one"
    docker rm -f "$(docker ps -q --filter "label=app=web" | head -1)" | cut -c1-12
  fi
  sleep 2
done

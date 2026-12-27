#!/bin/sh
# Day 13 broken cluster: creates 2 broken deployments in namespace day13.
# Run it, then fix them without reading this file.
set -e
kubectl create namespace day13
kubectl -n day13 create deployment api --image=nginx:1.28 --replicas=4
kubectl -n day13 rollout status deployment/api --timeout=120s
kubectl -n day13 set image deployment/api nginx=nginx:1.29
kubectl -n day13 rollout status deployment/api --timeout=120s
kubectl -n day13 set image deployment/api nginx=nginx:1.29-alpine-slim-x
kubectl -n day13 create deployment shop --image=nginx:1.29 --replicas=3 --dry-run=client -o yaml |
  kubectl set resources --local -f - --requests=cpu=24,memory=64Mi -o yaml |
  kubectl apply -f -
echo "Done. Now: kubectl get deploy,rs,pods -n day13"

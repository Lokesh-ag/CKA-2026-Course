#!/usr/bin/env bash
# kubelet.sh NODE: a tiny "kubelet" for one node.
# Starts a container for every pod assigned to NODE, removes containers whose pod is gone.
source ./common.sh
NODE=${1:?usage: ./kubelet.sh worker-1}
while true; do
  mine=$(e get /registry/pods/ --prefix | paste - - | grep "node=$NODE$" | cut -f1 | sed 's#.*/##')
  for pod in $mine; do
    if [ -z "$(docker ps -q --filter name=^$pod$)" ]; then
      docker rm -f "$pod" >/dev/null 2>&1
      docker run -d --name "$pod" --label tinyk8s=$NODE nginx:1.29 >/dev/null
      echo "kubelet $NODE: started container $pod"
    fi
  done
  for c in $(docker ps -a --filter label=tinyk8s=$NODE --format '{{.Names}}'); do
    echo "$mine" | grep -qx "$c" || { docker rm -f "$c" >/dev/null; echo "kubelet $NODE: removed container $c"; }
  done
  sleep 2
done

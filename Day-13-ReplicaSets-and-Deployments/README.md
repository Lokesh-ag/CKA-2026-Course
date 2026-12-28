# Day 13: ReplicaSets and Deployments

▶️ **Video:** https://youtu.be/CT3po0yatcQ (public Saturday 16 Jan 2027, 17:00 Berlin)

## Who owns what

| Object | What it does | Missing |
|---|---|---|
| a bare Pod | runs containers | node dies, pod is gone, nobody brings it back |
| ReplicaSet | keeps N identical pods running | no versions, no updates |
| Deployment | manages ReplicaSets | updates, history, rollback |

You create Deployments. They create ReplicaSets, and ReplicaSets create Pods. Each pod's `ownerReferences` names its ReplicaSet, and each ReplicaSet finds its pods by labels, including `pod-template-hash`.

```bash
kubectl create deployment web --image=nginx:1.28 --replicas=3
kubectl get deploy,rs,pods -l app=web
kubectl get pod POD_NAME -o jsonpath='{.metadata.ownerReferences[0].kind}'
```

## Self-healing and scaling

```bash
kubectl delete pod POD_NAME        # a new pod takes its place
kubectl scale deployment web --replicas=5
```

## Rolling update and rollback

```bash
kubectl set image deployment/web nginx=nginx:1.29
kubectl rollout status deployment/web
kubectl get rs -l app=web           # new RS 5 pods, old RS 0 (kept for rollback)
kubectl annotate deployment/web kubernetes.io/change-cause="nginx 1.29" --overwrite
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
kubectl rollout undo deployment/web --to-revision=1
```

`strategy.rollingUpdate`: `maxSurge` 25% (extra pods allowed during the update, rounded up) and `maxUnavailable` 25% (pods allowed to be missing, rounded down). `type: Recreate` stops all old pods first: downtime.

A bad image never takes over: the update stops while most old pods keep serving.

`set image` needs the **container** name, not the image name. With `create deployment` the container is named after the image (`nginx`). Not sure? `kubectl describe deploy web`.

## Broken cluster

```bash
sh broken.sh
kubectl get deploy,rs,pods -n day13
```

- deployment `api` is stuck halfway through a rollout
- deployment `shop` shows 0 of 3 ready

Fix both, then roll `api` back to its last working version. Don't read the script first.

## Your task (about 30 minutes)
1. Create `web` with 3 replicas, find its ReplicaSet and owner references.
2. Delete a pod and watch it come back, then scale to 5.
3. `set image` to a new version, watch `rollout status` and both ReplicaSets.
4. Break it with a bad tag, then `rollout undo`.
5. Broken cluster: fix the 2 deployments in namespace `day13`.

Solution: [solution.md](solution.md).

⬅️ [Day 12](../Day-12-Pods-in-Depth/) · ➡️ Day 14: app design for Kubernetes

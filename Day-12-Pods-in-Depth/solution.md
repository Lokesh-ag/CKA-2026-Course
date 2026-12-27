# Day 12 solution

## 1. Restart policies
```text
NAME    READY   STATUS             RESTARTS      AGE
crash   0/1     CrashLoopBackOff   3 (20s ago)   60s
fail    0/1     Error              2 (15s ago)   45s
once    0/1     Completed          0             30s
```
`once` (Never) ends `Completed` (phase Succeeded). `fail` (OnFailure, exit 3) restarts. `crash` (Always) restarts too, with a longer wait each time: 10 s, 20 s, 40 s, up to 5 minutes. The status switches between `Error` and `CrashLoopBackOff` while it waits.

## 2. Exit code
`kubectl describe pod crash`:
```text
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
    Restart Count:  4
```

## 3. ImagePullBackOff
```bash
kubectl run badimg --image=nginx:1.299
kubectl describe pod badimg | tail -5     # Failed to pull image "nginx:1.299" ... not found
kubectl set image pod/badimg badimg=nginx:1.29
```
The image is one of the few pod fields you can change in place.

## 4. Grace period
```bash
kubectl run s1 --image=busybox:1.37 -- sleep 3600
time kubectl delete pod s1                          # about 31 s
kubectl run s2 --image=busybox:1.37 -- sleep 3600
kubectl delete pod s2 --grace-period=0 --force      # at once
```

## 5. Broken cluster (namespace day12)

| Pod | Status | Clue | Fix |
|---|---|---|---|
| `worker` | `CrashLoopBackOff` | `kubectl logs worker -n day12`: `sh: sleeep: not found`, exit code 127 | `sleeep` → `sleep`. The command can't be changed on a running pod: fix the file, delete the pod, apply again |
| `frontend` | `ImagePullBackOff` | events: `Back-off pulling image "ngnix:1.29"` | `kubectl set image pod/frontend web=nginx:1.29 -n day12` |
| `backend` | `Pending` | events: `0/3 nodes are available: ... 2 Insufficient cpu` | it asks for 40 CPUs: change `cpu: "40"` to `cpu: 100m`, delete and apply again |

```bash
kubectl delete pod worker backend -n day12 --grace-period=0 --force
# fix 01-worker.yaml and 03-backend.yaml, then
kubectl apply -f broken/
kubectl get pods -n day12       # all 3 Running
kubectl delete namespace day12
```

Tested 27 Dec 2026 on kind with Kubernetes v1.37.0 (3 nodes).

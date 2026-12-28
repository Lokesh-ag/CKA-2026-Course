# Day 12: Pods in depth

▶️ **Video:** https://youtu.be/z6cyQCBbjhM (public Saturday 9 Jan 2027, 17:00 Berlin)

## The pod life cycle

| Phase | Meaning |
|---|---|
| `Pending` | accepted, but not running yet (waiting for a node or for images) |
| `Running` | on a node, at least one container running |
| `Succeeded` | all containers exited with 0 and won't restart |
| `Failed` | all containers stopped, at least one with an error |
| `Unknown` | the node stopped reporting |

Container states: `Waiting`, `Running`, `Terminated` (see them in `kubectl describe pod`).

## Restart policies

| restartPolicy | Restarts when | Typical use |
|---|---|---|
| `Always` (default) | always | web servers, anything long-running |
| `OnFailure` | exit code is not 0 | batch work |
| `Never` | never | one-off commands |

```bash
kubectl run once --image=busybox:1.37 --restart=Never -- sh -c 'echo hello; sleep 2'
kubectl run fail --image=busybox:1.37 --restart=OnFailure -- sh -c 'exit 3'
kubectl run crash --image=busybox:1.37 -- sh -c 'echo starting; exit 1'
kubectl get pods -w
```

## The 3 errors you'll see most

| Status | Where to look | Usual cause |
|---|---|---|
| `CrashLoopBackOff` | `kubectl logs` (`--previous` after a restart), exit code in `describe` | the app exits: bad command, missing config |
| `ImagePullBackOff` / `ErrImagePull` | events at the end of `describe` | wrong image name or tag, private registry |
| `Pending` | events: the scheduler's message | no node has enough CPU or memory, taints, selectors |

Exit codes: `0` ok, `1` app error, `127` command not found, `137` killed (SIGKILL, often out of memory), `143` stopped with SIGTERM.

## How a pod stops

`kubectl delete pod` sends SIGTERM, waits `terminationGracePeriodSeconds` (30 s), then SIGKILL. `sleep` ignores SIGTERM, so it takes the full 30 s. `--grace-period=0 --force` removes it at once: fine in a lab, careful in production.

## Pod triage in 3 commands

```bash
kubectl get pods            # which status?
kubectl describe pod NAME   # events and exit codes
kubectl logs NAME           # what the app said
```

## Broken cluster

```bash
kubectl apply -f broken/
kubectl get pods -n day12
```

3 pods in namespace `day12`, each broken in a different way. Make all 3 `Running` and change only what is wrong.

## Your task (about 30 minutes)
1. Run one pod per `restartPolicy` and watch the RESTARTS column.
2. Make a `CrashLoopBackOff` and find the exit code in `describe`.
3. Make an `ImagePullBackOff` with a bad tag, then fix the tag.
4. Delete a `sleep` pod normally and time it, then with `--grace-period=0 --force`.
5. Broken cluster: fix the 3 pods in namespace `day12`.

Solution: [solution.md](solution.md).

⬅️ [Day 11](../Day-11-YAML-for-Kubernetes/) · ➡️ [Day 13: ReplicaSets and Deployments](../Day-13-ReplicaSets-and-Deployments/)

# Day 11: YAML for Kubernetes

▶️ **Video:** https://youtu.be/086cdqxa3Ms (public Wednesday 13 Jan 2027, 17:00 Berlin)

## YAML in three rules

```yaml
name: hello            # 1. key: value (a space after the colon)

metadata:              # 2. indent = inside (spaces, never tabs)
  name: hello
  labels:
    app: hello

containers:            # 3. a dash = one item of a list
- name: web
  image: nginx:1.29
```

Traps: **tabs** are not allowed, **one space off** changes the structure, and values like `yes`, `no` or `1.29` need quotes if you mean text.

## The 4 fields every object has

| Field | What it is |
|---|---|
| `apiVersion` | which API group and version (`v1`, `apps/v1`) |
| `kind` | the object type (`Pod`, `Deployment`) |
| `metadata` | name, namespace, labels |
| `spec` | what you want |

The cluster adds a fifth, `status`: what it has. You write `spec`, Kubernetes writes `status`.

```bash
kubectl api-resources                 # every kind with its apiVersion and short name
kubectl apply -f pod.yaml
kubectl get pod hello -o yaml
kubectl get pod hello -o jsonpath='{.status.phase}'
```

## Generate, don't type

```bash
kubectl run web --image=nginx:1.29 --dry-run=client -o yaml | tee web.yaml
kubectl create deployment web2 --image=nginx:1.29 --replicas=2 --dry-run=client -o yaml | tee web2.yaml
kubectl explain pod.spec.containers.image
kubectl explain pod.spec.containers --recursive
```

## apply, diff, apply again

```bash
kubectl apply -f web2.yaml
# change replicas: 2 to 4 in web2.yaml
kubectl diff -f web2.yaml
kubectl apply -f web2.yaml            # deployment.apps/web2 configured
```

## Exam speed tips

```bash
alias k=kubectl
export do="--dry-run=client -o yaml"
k run web --image=nginx:1.29 $do | tee pod.yaml
```

In vim: `:set expandtab` so the tab key types spaces.

## Your task (about 25 minutes)
1. Write [pod.yaml](pod.yaml) by hand from memory, apply it, check it's Running.
2. Find the `status` field with `-o yaml`, and the phase with jsonpath.
3. Generate a Deployment with `--dry-run=client -o yaml`, set 3 replicas, apply.
4. Change replicas, run `kubectl diff`, then apply again.
5. Fix the 3 broken files in [broken/](broken/) using only the error messages: `kubectl apply -f broken/tab.yaml` and so on.

Solution: [solution.md](solution.md).

⬅️ [Day 10](../Day-10-Your-Lab-kind-and-kubectl/) · ➡️ [Day 12: Pods in depth](../Day-12-Pods-in-Depth/)

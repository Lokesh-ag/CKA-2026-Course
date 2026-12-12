# Ep 1: What changed in 2026, the exam, the study plan and your practice cluster

▶️ **Video:** https://youtu.be/rfIkJ5xv-gM

## What you'll learn

- How the CKA exam works in 2026 (Kubernetes v1.37, 2 hours, 66% to pass)
- The 5 domains and their weights
- What's new: Helm, Kustomize, Gateway API, CRDs/operators, CNI/CSI/CRI
- What older tutorials get wrong now (containerd, native sidecars, in-place resize, cgroup v2)
- Build a 3-node practice cluster with kind
- Three speed habits for the exam
- Your first troubleshooting task

## 1. Build the practice cluster

[`kind-cka.yaml`](kind-cka.yaml) creates one control plane and two workers:

```bash
kind create cluster --name cka --config kind-cka.yaml
kubectl get nodes
```

Expected: three nodes, all `Ready`. Delete it any time with `kind delete cluster --name cka`.

## 2. Set up for speed

Add [`bashrc-snippet.sh`](bashrc-snippet.sh) to your `~/.bashrc`, then `source ~/.bashrc`:

```bash
alias k=kubectl
source <(kubectl completion bash)
complete -o default -F __start_kubectl k
export do="--dry-run=client -o yaml"
```

The exam terminal already has `k` and completion; the point is the muscle memory.

Generate YAML instead of typing it:

```bash
k create deploy api --image=nginx --replicas=3 $do > api.yaml
k apply -f api.yaml
```

Forgot a field? Ask the cluster:

```bash
k explain pod.spec.containers.resources
```

## 3. Native sidecar (new style)

[`native-sidecar.yaml`](native-sidecar.yaml): an init container with `restartPolicy: Always` keeps running next to the app.

```bash
k apply -f native-sidecar.yaml
k get pod sidecar-demo   # READY 2/2
```

## 🔧 Fix-it task

Make this pod run:

```bash
k run web --image=ngnix
```

<details>
<summary>Hint</summary>

`k get pod web` shows `ImagePullBackOff`. Read the **Events** at the bottom of `k describe pod web`.
</details>

<details>
<summary>Solution</summary>

The image name is misspelled.

```bash
k set image pod/web web=nginx
k get pod web    # 1/1 Running
```

The loop you'll use in almost every troubleshooting task: **get → describe → read the events → fix → check again**.
</details>

## Next episode

What really happens when you run `kubectl apply`: the architecture, one component at a time.

# Day 10 solution

## 1. Create the cluster
```text
$ kind create cluster --config kind-3node.yaml
Creating cluster "cka" ...
 ✓ Ensuring node image (kindest/node:v1.37.0)
 ✓ Preparing nodes 📦 📦 📦
 ...
Set kubectl context to "kind-cka"
$ kubectl get nodes
NAME                STATUS   ROLES           AGE   VERSION
cka-control-plane   Ready    control-plane   60s   v1.37.0
cka-worker          Ready    <none>          45s   v1.37.0
cka-worker2         Ready    <none>          45s   v1.37.0
```

## 2. The 7 parts in kube-system
`kubectl get pods -n kube-system -o wide` shows:
- control plane node: `etcd-cka-control-plane`, `kube-apiserver-...`, `kube-controller-manager-...`, `kube-scheduler-...`
- every node: `kube-proxy-...` and the network plugin `kindnet-...`
- `coredns-...` (2 pods)

The kubelet and containerd are not pods: they run as services inside each node (`docker exec cka-worker systemctl status kubelet`).

## 3. The 3 lists
`clusters`, `users`, `contexts`, plus `current-context: kind-cka`. Check with `kubectl config view`.

## 4. Two clusters
```bash
kind create cluster --name dev
kubectl config get-contexts     # * marks the current one: kind-dev
kubectl config use-context kind-cka
kubectl --context kind-dev get nodes
kind delete cluster --name dev
```

## 5. Default namespace
```bash
kubectl create namespace lab
kubectl config set-context --current --namespace=lab
kubectl create deployment web --image=nginx:1.29 --replicas=3
kubectl get pods -o wide        # 3 pods spread over cka-worker and cka-worker2
```

Tested 27 Dec 2026 with kind and Kubernetes v1.37.0.

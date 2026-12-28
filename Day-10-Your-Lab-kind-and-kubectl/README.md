# Day 10: Your lab, kind and kubectl

▶️ **Video:** https://youtu.be/XZyvloavx3o (public Wednesday 6 Jan 2027, 17:00 Berlin)

From today you have a real cluster: 3 Kubernetes v1.37 nodes running as Docker containers on your laptop, made with [kind](https://kind.sigs.k8s.io/) (Kubernetes in Docker). Every day from now on uses this cluster, so keep it.

## Install

You need Docker from Day 1. Then install `kind` and `kubectl` from the official pages:

- kind: https://kind.sigs.k8s.io/docs/user/quick-start/#installation
- kubectl: https://kubernetes.io/docs/tasks/tools/

```bash
kind version
kubectl version --client
```

## Create the 3-node cluster

```bash
kind create cluster --config kind-3node.yaml
kubectl get nodes -o wide
kubectl get pods -n kube-system
```

[kind-3node.yaml](kind-3node.yaml) has one control plane and two workers. The cluster is called `cka`, so the kubectl context is `kind-cka`.

## Inside a node

Each node is a container. Inside it, containerd runs the pods (Day 6):

```bash
docker ps
docker exec -it cka-worker bash
crictl ps        # inside the node
exit
```

## kubeconfig: clusters, users, contexts

`~/.kube/config` has 3 lists: **clusters** (where), **users** (who) and **contexts** (a cluster + a user + a default namespace). `current-context` picks one.

```bash
kubectl config get-contexts
kind create cluster --name dev
kubectl config use-context kind-cka
kubectl --context kind-dev get nodes
kubectl config set-context --current --namespace=lab
kubectl create namespace lab
kubectl create deployment web --image=nginx:1.29 --replicas=3
```

## Exam habit

Every exam task starts with a `kubectl config use-context ...` line. Copy it and run it first, every time.

## Stop, start, delete

```bash
docker stop cka-control-plane cka-worker cka-worker2    # pause the lab
docker start cka-control-plane cka-worker cka-worker2   # continue
kind delete cluster --name dev                          # remove a cluster
```

## Your task (about 25 minutes)
1. Install kind and kubectl, then create the 3-node cluster.
2. Find all 7 parts from Day 8 in `kube-system`.
3. Name the 3 lists in your kubeconfig.
4. Create a second cluster `dev`, switch between the two contexts, then delete `dev`.
5. Set namespace `lab` in your context and deploy `web` with 3 replicas.

Solution: [solution.md](solution.md).

⬅️ [Day 9](../Day-09-What-Happens-On-Create/) · ➡️ [Day 11: YAML for Kubernetes](../Day-11-YAML-for-Kubernetes/)

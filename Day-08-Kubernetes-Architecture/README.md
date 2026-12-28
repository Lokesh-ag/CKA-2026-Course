# Day 8: Kubernetes architecture

▶️ **Video:** https://youtu.be/qRTeEGsgiac (public Saturday 2 Jan 2027, 17:00 Berlin)

## What you learn
- A cluster = **control plane** (the brain: decides) + **worker nodes** (the muscle: run your apps).
- The 7 parts, one job each:

| Part | Where | Job |
|---|---|---|
| kube-apiserver | control plane | front door: authenticates, authorizes, validates, stores. Only part that talks to etcd |
| etcd | control plane | key-value store: every object lives under `/registry/...` (backup on Day 53) |
| kube-scheduler | control plane | picks a node for each new pod (filter, then score). Never starts containers |
| kube-controller-manager | control plane | runs the controllers (Deployment, ReplicaSet, Node, Job, ...): reconcile loops |
| kubelet | every node | starts the pods for its node through CRI (containerd), runs probes, reports status. A systemd service, not a pod |
| kube-proxy | every node | iptables or nftables rules so Service traffic reaches healthy pods |
| add-ons | cluster | CNI plugin (pod IPs), CoreDNS (names), metrics-server |

- **Hub and spoke:** no part talks to another directly. Everyone **watches** the API server and reacts.

## Hands-on: run etcd and watch it (any machine with Docker)

```bash
docker run -d --name etcd gcr.io/etcd-development/etcd:v3.7.5 \
  etcd --listen-client-urls http://0.0.0.0:2379 --advertise-client-urls http://127.0.0.1:2379
docker exec etcd etcdctl version
docker exec etcd etcdctl endpoint health
```

Store two "pods" the way Kubernetes does (real clusters store protobuf, not JSON):

```bash
docker exec etcd etcdctl put /registry/pods/default/web '{"image":"nginx:1.29","node":""}'
docker exec etcd etcdctl put /registry/pods/default/api '{"image":"httpd:2.4","node":""}'
docker exec etcd etcdctl get /registry --prefix --keys-only
docker exec etcd etcdctl get /registry/pods/default/web
```

Watch: how every part gets notified. Terminal 2:

```bash
docker exec etcd etcdctl watch /registry --prefix
```

Terminal 1 (you are the scheduler):

```bash
docker exec etcd etcdctl put /registry/pods/default/web '{"image":"nginx:1.29","node":"worker-1"}'
docker exec etcd etcdctl del /registry/pods/default/api
```

Terminal 2 prints a `PUT` and a `DELETE` event at once. Bonus: `docker restart etcd`, then list the keys again: the data is still there.

Clean up: `docker rm -f etcd`

## Preview: the control plane as pods (Day 10, kind)

```text
kubectl get pods -n kube-system
coredns-...                                  Running
etcd-kind-control-plane                      Running
kindnet-...                                  Running
kube-apiserver-kind-control-plane            Running
kube-controller-manager-kind-control-plane   Running
kube-proxy-...                               Running
kube-scheduler-kind-control-plane            Running
```

On kubeadm clusters these are **static pods** from `/etc/kubernetes/manifests` (Day 17).

## Your task (about 20 minutes)
1. Draw the cluster from memory: control plane, workers, all 7 parts.
2. Run etcd in Docker and check it is healthy.
3. `put`, `get` and list keys under `/registry`.
4. Start a `watch`, then change and delete a key from a second terminal.
5. Fill in the table: which part broke?

| Symptom | Look at |
|---|---|
| `kubectl` times out | ? |
| new pods stuck in `Pending` | ? |
| a Deployment creates no pods | ? |
| node `NotReady` | ? |
| a Service sends no traffic | ? |

Solution: [solution.md](solution.md).

⬅️ [Day 7](../Day-07-Why-Kubernetes/) · ➡️ [Day 9: what happens when you create a Deployment](../Day-09-What-Happens-On-Create/)

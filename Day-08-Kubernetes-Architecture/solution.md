# Day 8 solution

## 1. The drawing
Control plane: kube-apiserver (hub), etcd (only the API server talks to it), kube-scheduler, kube-controller-manager. Every node: kubelet, kube-proxy, containerd. Add-ons: CNI plugin, CoreDNS, metrics-server. All arrows point to the API server.

## 2-4. etcd
```text
$ docker exec etcd etcdctl endpoint health
127.0.0.1:2379 is healthy: successfully committed proposal: took = 20.6ms
$ docker exec etcd etcdctl get /registry --prefix --keys-only
/registry/pods/default/api
/registry/pods/default/web
```
The watch terminal prints:
```text
PUT
/registry/pods/default/web
{"image":"nginx:1.29","node":"worker-1"}
DELETE
/registry/pods/default/api
```
`get ... -w json` also shows `create_revision`, `mod_revision` and `version`: etcd keeps a revision number for every change, which is what watches build on.

## 5. Which part broke?
| Symptom | Look at |
|---|---|
| `kubectl` times out | kube-apiserver (or etcd behind it), or a wrong kubeconfig |
| new pods stuck in `Pending` | kube-scheduler, or no node fits (resources, taints) |
| a Deployment creates no pods | kube-controller-manager |
| node `NotReady` | kubelet, containerd, or the CNI plugin |
| a Service sends no traffic | kube-proxy, or the Service selector does not match the pod labels |

Tested 26 Dec 2026 with etcd v3.7.5 in Docker 29.9.

# Day 9 solution

## 1. The 8 steps
kubectl POSTs the Deployment → API server checks (authn, authz, admission, validation) and stores it in etcd → Deployment controller creates a ReplicaSet → ReplicaSet controller creates 3 Pods → scheduler binds each Pod to a node → kubelet on that node starts it through CRI/containerd (sandbox, CNI, pull, create, start) → kubelet reports Running → `kubectl get pods` reads it back.

## 2-3. Logs after `put /registry/deployments/web 3`
```text
controller: web wants 3, has 0: created pod web-290569
controller: web wants 3, has 1: created pod web-ef27d7
controller: web wants 3, has 2: created pod web-33f342
scheduler: web-290569 -> worker-1
scheduler: web-33f342 -> worker-2
scheduler: web-ef27d7 -> worker-1
kubelet worker-1: started container web-290569
kubelet worker-1: started container web-ef27d7
kubelet worker-2: started container web-33f342
```
(Pod names are random.)

## 4. Heal and scale
- `docker rm -f web-ef27d7`: within 2 seconds `kubelet worker-1: started container web-ef27d7`. The pod record in etcd never changed; the kubelet fixed its own node.
- Scale to 5: the controller creates 2 pod records, the scheduler places them on the node with fewer pods, the kubelets start them.
- Scale to 1: the controller deletes pod records, and each kubelet removes the containers whose pod is gone.

## 5. Bonus: stop kubelet worker-2
Its containers keep running (nobody removes them), but nothing heals them any more, and new pods scheduled to worker-2 never start, because the scheduler does not know the node is dead. In real Kubernetes the kubelet sends heartbeats; the **node controller** marks the node `NotReady` after about 40 seconds and, after a few minutes, the pods are evicted and the ReplicaSet controller recreates them on healthy nodes. Our tiny version has no node controller, so its pods are simply lost.

Tested 26 Dec 2026 with etcd v3.7.5, Docker 29.9 and nginx:1.29.

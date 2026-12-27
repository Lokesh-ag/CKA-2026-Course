# Day 9: What happens when you create a Deployment

▶️ **Video:** https://youtu.be/1_VfG82CtIg (public Saturday 9 Jan 2027, 17:00 Berlin)

## The 8 steps

```text
kubectl create deployment web --image=nginx:1.29 --replicas=3
```

| # | Who | What happens |
|---|---|---|
| 1 | kubectl | reads `~/.kube/config`, builds a Deployment object, sends an HTTPS `POST` (see it with `-v=6`) |
| 2 | kube-apiserver | authentication → authorization (RBAC) → admission → validation → saved in etcd → `201 Created`. **Nothing runs yet** |
| 3 | Deployment controller | sees the new Deployment, creates a ReplicaSet `web-<hash>` |
| 4 | ReplicaSet controller | wants 3, has 0: creates 3 Pods (`Pending`, no node) |
| 5 | kube-scheduler | filters + scores nodes, writes the node name into each Pod (binding) |
| 6 | kubelet on that node | CRI → containerd: pod sandbox (pause container), CNI gives the IP, pull image, create, start |
| 7 | kubelet | reports `Running` + pod IP back to the API server |
| 8 | you | `kubectl get pods -o wide` reads the answer from etcd through the API server |

Every part only **watches** the API server and writes its result back. See the chain yourself:

```bash
kubectl describe pod <pod-name>     # Events: Scheduled, Pulling, Pulled, Created, Started
kubectl get events --sort-by=.lastTimestamp
```

## Hands-on: a tiny Kubernetes in bash (any machine with Docker)

About 70 lines of bash, with the real etcd as the database:

| Script | Plays the role of |
|---|---|
| [`controller.sh`](controller.sh) | ReplicaSet controller: keeps the right number of pod records |
| [`scheduler.sh`](scheduler.sh) | kube-scheduler: gives each pod without a node the node with the fewest pods |
| [`kubelet.sh`](kubelet.sh) `worker-1` / `worker-2` | kubelet: starts a Docker container for each pod on its node, removes orphans |
| [`common.sh`](common.sh) | one helper: `e` = `docker exec etcd etcdctl` |

```bash
chmod +x *.sh
docker run -d --name etcd gcr.io/etcd-development/etcd:v3.7.5 \
  etcd --listen-client-urls http://0.0.0.0:2379 --advertise-client-urls http://127.0.0.1:2379
```

Open 4 terminals in this folder and run one script in each:

```bash
./controller.sh
./scheduler.sh
./kubelet.sh worker-1
./kubelet.sh worker-2
```

In a 5th terminal, play kubectl:

```bash
docker exec etcd etcdctl put /registry/deployments/web 3     # create "web" with 3 replicas
docker ps --filter label=tinyk8s --format "{{.Names}} {{.Labels}}"
docker rm -f <one-of-the-containers>                          # the kubelet starts it again
docker exec etcd etcdctl put /registry/deployments/web 5     # scale up
docker exec etcd etcdctl put /registry/deployments/web 1     # scale down
```

Clean up: Ctrl+C in the 4 terminals, then

```bash
docker rm -f $(docker ps -aq --filter label=tinyk8s) etcd
```

## Where did the chain stop? (exam)

| What you see | Where it stopped |
|---|---|
| error from `kubectl` | steps 1-2: kubeconfig, RBAC, invalid YAML |
| Deployment exists, 0 pods | steps 3-4: kube-controller-manager |
| pods stuck in `Pending` | step 5: scheduler, no node fits |
| `ContainerCreating` for long | step 6: CNI, volumes, image pull |
| `ImagePullBackOff` | step 6: wrong image name or tag |
| `CrashLoopBackOff` | after step 6: the app itself exits |

## Your task (about 25 minutes)
1. Write the 8 steps from memory: who does what.
2. Run the tiny Kubernetes: etcd + 4 scripts in 4 terminals.
3. Create `web` with 3 replicas and follow the logs.
4. Remove a container, then scale to 5 and back to 1.
5. Bonus: stop `kubelet.sh worker-2` (Ctrl+C). What happens to its pods? Why?

Solution: [solution.md](solution.md).

⬅️ [Day 8](../Day-08-Kubernetes-Architecture/) · ➡️ [Day 10: your lab, kind and kubectl](../Day-10-Your-Lab-kind-and-kubectl/)

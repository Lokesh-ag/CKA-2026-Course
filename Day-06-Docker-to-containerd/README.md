# Day 6: From Docker to containerd (OCI, CRI, crictl)

▶️ **Video:** https://youtu.be/kCmDZn5QlkE (public Wednesday 30 Dec 2026, 17:00 Berlin)

## What you learn
- What really happens on `docker run`: docker CLI → dockerd → **containerd** → **runc** → Linux kernel (namespaces + cgroups).
- **OCI** (Open Container Initiative): the image, runtime and distribution specs. This is why Docker-built images run on any cluster.
- **CRI** (Container Runtime Interface): the gRPC API the kubelet uses. containerd and CRI-O speak it.
- Why Kubernetes removed **dockershim** in v1.24 (May 2022), and what that did and did not change.
- `ctr` (containerd's low-level tool), `nerdctl`, and **`crictl`**, the tool you use on Kubernetes nodes in the CKA exam.

## The chain

```text
before v1.24:  kubelet → dockershim → dockerd → containerd → runc
today:         kubelet → containerd (CRI plugin built in) → runc
your laptop:   docker  → dockerd → containerd → runc
```

## Hands-on (Linux with Docker installed)

On Mac or Windows, Docker Desktop runs inside a hidden VM, so `ctr` isn't reachable from your terminal. Do the drawing and the cheat sheet now, and the crictl part on Day 10 with kind (`docker exec -it kind-control-plane crictl ps`).

```bash
# containerd runs under Docker
ps -e | grep -E "dockerd|containerd$"
sudo ctr version
sudo ctr namespaces ls                 # moby = Docker's namespace

# find a Docker container inside containerd
docker run -d --name web nginx:1.29
sudo ctr -n moby containers ls

# run a container with containerd only (default namespace)
sudo ctr images pull docker.io/library/nginx:1.29
sudo ctr run -d docker.io/library/nginx:1.29 web1
sudo ctr tasks ls
docker ps --format "{{.Names}}"        # web1 is not here: different namespace
```

Clean up:

```bash
sudo ctr tasks kill web1 && sleep 1 && sudo ctr tasks rm web1 && sudo ctr containers rm web1
docker rm -f web
```

## crictl on a Kubernetes node (preview, you get a node on Day 10)

`/etc/crictl.yaml`:

```yaml
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
```

| On your laptop | On a Kubernetes node |
|---|---|
| `docker ps` | `crictl ps` |
| `docker ps -a` | `crictl ps -a` |
| `docker images` | `crictl images` |
| `docker logs ID` | `crictl logs ID` |
| `docker exec -it ID sh` | `crictl exec -it ID sh` |
| `docker inspect ID` | `crictl inspect ID` |
| (no pods) | `crictl pods` |

Node troubleshooting preview (Day 58):

```bash
systemctl status containerd
journalctl -u containerd --no-pager | tail
systemctl status kubelet
crictl ps -a
```

## Which tool when

| Tool | Talks to | Use it for |
|---|---|---|
| `docker` | Docker Engine | build and run on your laptop |
| `ctr` | containerd | low-level debugging, ships with containerd |
| `nerdctl` | containerd | Docker-like commands without Docker |
| `crictl` | any CRI runtime | Kubernetes nodes, the CKA exam |

## Your task (about 20 minutes)
1. Draw the chain from memory: docker → dockerd → containerd → runc → kernel.
2. Linux: `sudo ctr namespaces ls` and find your Docker container in `moby`.
3. Linux: run nginx with `ctr`, list it with `ctr tasks ls`, then clean up.
4. Write your own docker → crictl cheat sheet (6 commands).

Solution: [solution.md](solution.md).

⬅️ [Day 5](../Day-05-Volumes-and-Networks/) · ➡️ [Day 7: why Kubernetes](../Day-07-Why-Kubernetes/)

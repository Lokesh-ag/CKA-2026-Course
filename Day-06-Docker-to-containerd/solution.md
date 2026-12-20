# Day 6 solution

## 1. The chain
- `docker` CLI sends the request to **dockerd** (Docker Engine: builds, networks, volumes, port mapping).
- dockerd asks **containerd** to pull the image, prepare the snapshot (file system) and manage the container.
- containerd starts a **shim** and calls **runc**, which asks the **Linux kernel** to create namespaces and cgroups, starts your process, and exits.
- On a Kubernetes node the **kubelet** talks to containerd directly through **CRI**.

## 2. Docker containers in containerd
`sudo ctr namespaces ls` shows `moby`. `sudo ctr -n moby containers ls` lists the full ID of every Docker container (compare with `docker ps --no-trunc`).

## 3. ctr run
`ctr tasks ls` shows `web1  <pid>  RUNNING`. `docker ps` does not show it because it lives in containerd's `default` namespace, not in `moby`. Clean-up order: kill the task, delete the task, delete the container.

## 4. Cheat sheet
docker ps → crictl ps · docker ps -a → crictl ps -a · docker images → crictl images · docker logs → crictl logs · docker exec -it → crictl exec -it · docker inspect → crictl inspect. Only crictl has `crictl pods`, because only the CRI knows about pods.

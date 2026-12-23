# Day 5: Docker Volumes and Networks

▶️ **Video:** https://youtu.be/vpI07vNKJmM (public Wednesday 30 Dec 2026, 17:00 Berlin)

## What you learn
- Why data disappears: the container's writable layer is deleted with the container.
- Three ways to keep data outside it: **named volumes**, **bind mounts** and **tmpfs**.
- `-v` vs `--mount`, and read-only mounts.
- The three built-in networks: `bridge`, `host`, `none`.
- Why containers can't find each other by name on the default bridge, and how a **user-defined network** gives you built-in DNS.
- Published ports (`-p`) vs container-to-container traffic.

## Files

```text
Day-05-Volumes-and-Networks/
├── site/index.html        ← page for the bind-mount demo
├── visits-app/            ← Flask visit counter that stores its count in Redis
│   ├── app.py
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .dockerignore
└── solution.md
```

## 1. Containers forget

```bash
docker run -it --name box alpine sh
# inside: echo "day 5" > /note.txt && exit
docker rm box
docker run --rm alpine cat /note.txt     # No such file or directory
```

## 2. Named volumes

```bash
docker volume create notes
docker run --rm -v notes:/data alpine sh -c 'echo hello | tee -a /data/log.txt'
docker run --rm -v notes:/data alpine sh -c 'echo again | tee -a /data/log.txt; cat /data/log.txt'
docker volume ls
docker volume inspect notes --format '{{ .Mountpoint }}'
```

A real database (check each image's docs on Docker Hub for its data path; for postgres 17 it is `/var/lib/postgresql/data`):

```bash
docker run -d --name db -e POSTGRES_PASSWORD=secret -v pgdata:/var/lib/postgresql/data postgres:17
docker exec db psql -U postgres -c "CREATE TABLE notes(t text); INSERT INTO notes VALUES ('survives');"
docker rm -f db
docker run -d --name db -e POSTGRES_PASSWORD=secret -v pgdata:/var/lib/postgresql/data postgres:17
docker exec db psql -U postgres -c "SELECT * FROM notes;"   # the row is still there
```

`docker rm` never deletes a named volume. `docker volume rm pgdata` does.

## 3. Bind mounts

```bash
cd Day-05-Volumes-and-Networks
docker run -d --name web -p 8080:80 -v "$PWD/site":/usr/share/nginx/html:ro nginx:1.29
curl localhost:8080
sed -i 's/Day 5/my laptop/' site/index.html    # macOS: sed -i '' 's/Day 5/my laptop/' site/index.html
curl localhost:8080                            # changed, no rebuild
```

The same mounts in the long form:

```bash
--mount type=volume,src=pgdata,dst=/var/lib/postgresql/data
--mount type=bind,src="$PWD/site",dst=/usr/share/nginx/html,readonly
--mount type=tmpfs,dst=/tmp/cache
```

## 4. Networks

```bash
docker network ls
docker rm -f web
docker run -d --name web nginx:1.29
docker run --rm busybox wget -qO- http://web       # bad address 'web' (default bridge has no DNS)

docker network create appnet
docker run -d --name web2 --network appnet nginx:1.29
docker run --rm --network appnet busybox wget -qO- http://web2   # works by name
```

## 5. Put it together: visits + redis

```bash
cd visits-app
docker run -d --name redis --network appnet -v redisdata:/data redis:8 redis-server --appendonly yes
docker build -t visits:1.0 .
docker run -d --name visits --network appnet -p 5000:5000 visits:1.0
curl localhost:5000; curl localhost:5000; curl localhost:5000

docker rm -f redis
docker run -d --name redis --network appnet -v redisdata:/data redis:8 redis-server --appendonly yes
curl localhost:5000      # Visit number 4: data survived, app found the new container by name
```

Only `visits` publishes a port. Redis stays private inside `appnet`.

## Your task (about 25 minutes)
1. Prove a file disappears without a volume, and survives with one.
2. Serve your own page with nginx and a bind mount, and edit it live.
3. Show `wget http://web` failing on the default bridge and working on your own network.
4. Run visits + redis, delete redis, and keep the count.
5. Bonus: run `docker network inspect appnet` and find both IP addresses.

Solution: [solution.md](solution.md).

## Clean up

```bash
docker rm -f web web2 visits redis db
docker network rm appnet
docker volume rm notes pgdata redisdata
```

## Why this matters for Kubernetes
| Docker today | Kubernetes later |
|---|---|
| named volume | PersistentVolume + PersistentVolumeClaim (Day 28) |
| tmpfs / scratch space | emptyDir (Day 27) |
| every container gets an IP | every Pod gets an IP (Day 44) |
| find containers by name | Services + CoreDNS (Days 15, 45) |
| `-p` publish a port | NodePort, LoadBalancer, Gateway API |

⬅️ [Day 4](../Day-04-Multi-Stage-Builds/) · ➡️ Day 6: from Docker to containerd

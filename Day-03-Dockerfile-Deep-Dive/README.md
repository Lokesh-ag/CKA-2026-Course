# Day 3: Dockerfile Deep Dive

▶️ **Video:** https://youtu.be/6yxA7mX3JGU (public Wednesday 23 Dec 2026, 17:00 Berlin)

## What you learn
- The Dockerfile instructions you will actually use: `FROM`, `RUN`, `COPY`, `ENV`, `ARG`, `WORKDIR`, `USER`, `EXPOSE`, `CMD`, `ENTRYPOINT`.
- **Layer order**: put things that rarely change at the top and your code at the bottom, so rebuilds take about a second.
- Why you should **not run as root** inside a container.
- `CMD` vs `ENTRYPOINT`, and how they become `args` and `command` in a Kubernetes Pod.

## The app

Files in [greet-app/](greet-app/):

```text
greet-app/
├── app.py             ← a small Flask web app on port 5000
├── requirements.txt   ← flask==3.1.*
└── Dockerfile         ← the finished Dockerfile from the video
```

The app reads its greeting from the `GREETING` environment variable (default `Hello`).

## 1. FROM: pick your base image

| Base image | Size (about) | Notes |
|---|---|---|
| `python:3.13` | 1 GB | full Debian with compilers, rarely needed at runtime |
| `python:3.13-slim` | 120 MB | works with almost every library, **start here** |
| `python:3.13-alpine` | 50 MB | uses musl instead of glibc; some packages break or build slowly |

Always pin a version. Day 4 makes images smaller with multi-stage builds.

## 2. RUN: commands at build time

```dockerfile
# One layer: update, install and clean up together
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl \
 && rm -rf /var/lib/apt/lists/*
```

Separate `RUN` lines make separate layers. A later clean-up cannot shrink an earlier layer.
`RUN` runs at **build** time. `CMD` runs every time a container **starts**.

## 3. COPY and layer order

```dockerfile
# Slow: any code change reinstalls everything
COPY . .
RUN pip install -r requirements.txt

# Fast: dependencies are cached until requirements.txt changes
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
```

Use `COPY` for files. `ADD` can also download URLs and unpack archives, which you rarely want.

## 4. ENV and ARG

```bash
docker build -t greet:1.0 .
docker run -d -p 5000:5000 greet:1.0
docker run -d -p 5001:5000 -e GREETING=Namaste greet:1.0
curl localhost:5000      # Hello from Day 3!
curl localhost:5001      # Namaste from Day 3!
```

- `ENV`: available at build **and** run time, override with `-e`.
- `ARG`: build time only, set with `--build-arg NAME=value`.
- Never put passwords in either: anyone with the image can read them.

## 5. WORKDIR and USER

```dockerfile
RUN useradd --create-home appuser
WORKDIR /app        # use this instead of "cd" in RUN
...
USER appuser        # after everything that needs root
```

```bash
docker run --rm greet:1.0 whoami    # appuser
```

Many Kubernetes clusters reject Pods that run as root (Pod Security, Day 38).

## 6. EXPOSE and port mapping

`EXPOSE 5000` only documents the port. Publishing happens at run time:

```bash
docker run -d -p 8080:5000 greet:1.0   # laptop port 8080 → container port 5000
docker run -d -P --name g greet:1.0    # every exposed port → a random free port
docker port g
```

## 7. CMD vs ENTRYPOINT

[pinger/Dockerfile](pinger/Dockerfile):

```dockerfile
FROM alpine:3.22
ENTRYPOINT ["ping", "-c", "3"]   # the program that always runs
CMD ["localhost"]                # default arguments
```

```bash
cd pinger && docker build -t pinger .
docker run --rm pinger                       # ping -c 3 localhost
docker run --rm pinger example.com           # replaces CMD only
docker run --rm --entrypoint echo pinger hi  # replaces ENTRYPOINT
```

Always use **exec form** (`["..."]`). In shell form your app runs under `/bin/sh` and may never get the stop signal, so `docker stop` waits 10 seconds and kills it.

## 8. In Kubernetes: command and args

| Dockerfile | Pod spec |
|---|---|
| `ENTRYPOINT` | `command` |
| `CMD` | `args` |

```yaml
containers:
  - name: pinger
    image: pinger
    command: ["ping", "-c", "5"]   # replaces ENTRYPOINT
    args: ["kubernetes.io"]        # replaces CMD
```

## 9. docker run flags you'll use

| Flag | Meaning |
|---|---|
| `-d` | run in the background |
| `--name web` | give the container a name |
| `-p 8080:5000` | publish a port (host:container) |
| `-e KEY=value` | set an environment variable |
| `--rm` | delete the container when it exits |
| `-it` | interactive terminal (for a shell) |

`docker exec -it web sh` opens a shell in a running container, the twin of `kubectl exec`.

## ✅ Your task (about 20 minutes)

1. Write the Dockerfile for `greet-app` yourself, without looking. Make the default greeting `Hallo`.
2. Run two containers from the same image on different ports: one with the default, one with `-e GREETING=Namaste`.
3. Change `app.py`, rebuild, and check that the `pip install` step says `CACHED`.
4. Check that `whoami` inside the container is not `root`.

Solution: [solution.md](solution.md)

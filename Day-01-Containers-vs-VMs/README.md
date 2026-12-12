# Day 1: Containers vs Virtual Machines, and Your First Container

▶️ **Video:** coming Wednesday 16 December 2026, 17:00 Berlin time (link added here when it is live)

## What you learn
- Why containers exist: the "it works on my machine" problem.
- How a virtual machine works: hardware → host OS → hypervisor → a full guest OS per VM.
- How a container works: no guest OS, every container shares the host's Linux kernel, so it starts in about a second and is often tens of MB.
- Image vs container: the image is the read-only recipe, a container is a running copy of it. Images live in registries such as Docker Hub.
- The five commands you will use every day: `docker run`, `docker ps`, `docker logs`, `docker stop`, `docker rm`.

| | Virtual machine | Container |
|---|---|---|
| Size | gigabytes (full OS) | megabytes (app + libraries) |
| Start time | a minute or more | about a second |
| Operating system | its own guest OS | shares the host kernel |
| One laptop runs | a few | dozens |

## 1. Install Docker

| Your laptop | Install |
|---|---|
| Mac | [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) |
| Windows | [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) (uses WSL 2; the installer sets it up) |
| Linux | Docker Engine, see below |

Docker Desktop is free for personal use, education and small businesses; check [Docker's licence terms](https://docs.docker.com/subscription/desktop-license/) if you use it at a larger company.

**Linux (Ubuntu, Debian, Fedora, ...):** Docker's official convenience script:

```bash
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER     # use docker without sudo
# log out and back in, then:
docker version                    # you should see a Client AND a Server (Docker Engine) section
```

Full manual steps: [Install Docker Engine](https://docs.docker.com/engine/install/).

## 2. Your first container

```bash
docker run hello-world
```

What happened: Docker looked for the `hello-world` image locally, pulled it from Docker Hub, created a container, ran it (it printed `Hello from Docker!`), and the container **exited** because its program finished.

> A container lives only as long as its main process runs. Remember this: it explains many Kubernetes errors later (for example CrashLoopBackOff).

## 3. Run a web server

```bash
docker run -d --name web -p 8080:80 nginx
curl localhost:8080               # or open http://localhost:8080 in your browser
```

| Flag | Meaning |
|---|---|
| `-d` | detached: run in the background |
| `--name web` | a name you choose (otherwise Docker picks a random one) |
| `-p 8080:80` | laptop port 8080 → container port 80 |
| `nginx` | the image to run (always last) |

## 4. See, read, stop, remove

```bash
docker ps                 # running containers
docker ps -a              # all containers, including exited ones (hello-world: Exited (0))
docker logs web           # the container's output
docker logs -f web        # follow live, Ctrl+C to stop watching
docker stop web           # stop (the container still exists)
docker start web          # start it again
docker stop web
docker rm web             # delete it for good
docker rm -f web          # stop + remove in one step
docker run --rm hello-world   # removed automatically when it exits
```

`Exited (0)` means the program finished fine; any other exit code means something went wrong.

## Docker today → Kubernetes soon

| Docker | Kubernetes |
|---|---|
| `docker run nginx` | `kubectl run web --image=nginx` |
| `docker ps` | `kubectl get pods` |
| `docker logs web` | `kubectl logs web` |
| `docker rm web` | `kubectl delete pod web` |

Kubernetes nodes do not use Docker itself; they run containerd (Day 6). The images and containers are the same.

## Your task (about 10 minutes)
1. Install Docker and run `docker version`.
2. Run `hello-world`, then find it with `docker ps -a`.
3. Run nginx on port **8081** with the name **my-web**, and open it in your browser.
4. Read its logs, stop it and remove it. Remove the hello-world container too.
5. You are done when `docker ps -a` shows no containers.

Try it yourself first, then check [solution.md](solution.md). Tell me under the video when you are done.

**Next:** Day 2, images and your first Dockerfile.

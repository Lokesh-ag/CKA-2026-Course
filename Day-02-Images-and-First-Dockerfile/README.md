# Day 2: Docker Images and Your First Dockerfile

▶️ **Video:** coming Saturday 19 Dec 2026, 17:00 Berlin

## What you learn
- What an image really is: a stack of **read-only layers** plus a little config (command, port, env).
- Every container adds one thin **writable layer** on top, which is deleted with the container.
- How image names work: `registry/account/repository:tag`, for example `docker.io/library/python:3.13-slim`.
- Why `latest` is only a tag name, not "the newest version". Pin versions.
- Write a Dockerfile, then **build**, **tag** and **push** your own image to Docker Hub.

## 1. Pull and list images

```bash
docker pull python:3.13-slim     # download without running
docker images                    # list local images (repository, tag, image ID, size)
```

Each `Pull complete` line is one layer. Layers that another image already downloaded are reused.

## 2. Reading an image name

| Part | Example | Meaning |
|---|---|---|
| registry | `docker.io` | where the image lives (Docker Hub is the default) |
| account | `library` | official images live here, so you never type it |
| repository | `python` | the image name |
| tag | `3.13-slim` | usually a version (default: `latest`) |

Your own images: `yourname/hello-app:1.0` (your Docker Hub username first).

## 3. The app and the Dockerfile

Files in [hello-app/](hello-app/):

```text
hello-app/
├── app.py       ← a tiny web server on port 8000 (Python standard library only)
└── Dockerfile   ← the recipe
```

```dockerfile
FROM python:3.13-slim      # start from an existing image
WORKDIR /app               # create /app and make it the current folder
COPY app.py .              # copy app.py from your laptop into /app
EXPOSE 8000                # document the port (does NOT publish it)
CMD ["python", "app.py"]   # the command a container runs when it starts
```

Every instruction is explained in detail on Day 3.

## 4. Build and run

```bash
cd hello-app
docker build -t hello-app:1.0 .          # -t = name:tag, "." = build context (this folder)
docker images hello-app
docker run -d --name hello -p 8000:8000 hello-app:1.0
curl localhost:8000                      # Hello from my first image!
docker rm -f hello                       # the image stays
```

## 5. The build cache

Change the text in `app.py`, then:

```bash
docker build -t hello-app:1.1 .
```

`FROM` and `WORKDIR` show `CACHED`; only `COPY` runs again. Rule: when a layer changes, that layer **and every layer after it** are rebuilt, so the order of your Dockerfile matters (Day 3).

## 6. Tag and push to Docker Hub

Create a free account at [hub.docker.com](https://hub.docker.com/), then:

```bash
docker login
docker tag hello-app:1.0 yourname/hello-app:1.0    # a second name, same image ID
docker push yourname/hello-app:1.0
```

Only your own layers are uploaded; the Python layers show `Mounted from library/python`.

## 7. Run it from anywhere

```bash
docker rmi yourname/hello-app:1.0 hello-app:1.0
docker run -d -p 8000:8000 yourname/hello-app:1.0   # pulled from Docker Hub
curl localhost:8000
```

## Why this matters for the CKA

Kubernetes never builds images; it pulls them by name:

```yaml
spec:
  containers:
  - name: hello
    image: yourname/hello-app:1.0
```

A typo in the name or tag gives `ImagePullBackOff`, a classic troubleshooting task. Private registries need `imagePullSecrets` (Day 36).

## Your task (about 15 minutes)
1. Change the app to say `Hello from <your name>`.
2. Build it as `yourname/hello-app:2.0`.
3. Run it on port **8001** and check it with curl.
4. Push it to Docker Hub.
5. Delete it locally, then run it again straight from Docker Hub.

Try it yourself first, then check [solution.md](solution.md). Post your Docker Hub link under the video.

**Next:** Day 3, Dockerfile deep dive.

# Day 4: Multi-Stage Builds, Distroless and .dockerignore

▶️ **Video:** https://youtu.be/E3slMaWll3U (public Saturday 26 Dec 2026, 17:00 Berlin)

## What you learn
- Why image size matters in Kubernetes: every node pulls the image, and every extra tool is something to patch.
- **Multi-stage builds**: build in a big image, run in a tiny one. Only the last stage ships.
- `AS name` and `COPY --from=name`.
- **Distroless** and **scratch** images: no shell, no package manager.
- The same idea for Python (copy a virtual environment).
- `.dockerignore`, `docker build --target` and `docker history`.

## The app

Files in [hello-go/](hello-go/): a tiny Go web server on port 8080 that replies with its host name. You don't need to know Go.

```text
hello-go/
├── main.go
├── go.mod
├── Dockerfile.single   ← single stage (about 900 MB)
├── Dockerfile          ← multi-stage (about 10 MB)
└── .dockerignore
```

## 1. The single-stage way

```dockerfile
FROM golang:1.26
WORKDIR /src
COPY . .
RUN go build -o /hello .
EXPOSE 8080
CMD ["/hello"]
```

```bash
cd hello-go
docker build -t hello-go:1.0 -f Dockerfile.single .
docker images hello-go        # about 900 MB
```

The image still contains the Go compiler, a full Debian system and your source code. At runtime you only need the binary.

## 2. The multi-stage way

```dockerfile
# stage 1: build
FROM golang:1.26 AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -o /hello .

# stage 2: run
FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /hello /hello
EXPOSE 8080
ENTRYPOINT ["/hello"]
```

| Line | What it does |
|---|---|
| `AS build` | gives the stage a name |
| `CGO_ENABLED=0` | builds a static binary that needs no C library |
| `FROM ...distroless...:nonroot` | a second, tiny base image that runs as a normal user |
| `COPY --from=build` | copies a file out of the build stage |

```bash
docker build -t hello-go:2.0 .
docker images hello-go        # 2.0 is about 10 MB
docker run -d --name web -p 8080:8080 hello-go:2.0
curl localhost:8080           # Hello from Day 4! I am <container id>
```

## 3. What to run on

| Run-stage base | Size | Has |
|---|---|---|
| `scratch` | 0 MB | nothing at all |
| `gcr.io/distroless/static-debian12` | ~2 MB | CA certificates, time zones, a nonroot user |
| `gcr.io/distroless/base-debian12` | ~20 MB | adds glibc, for apps that need a C library |
| `alpine` | ~8 MB | a shell and a package manager |

Distroless has no shell:

```bash
docker exec -it web sh
# OCI runtime exec failed: exec: "sh": executable file not found in $PATH
```

In Kubernetes you debug such containers with `kubectl debug` (troubleshooting module).

## 4. Multi-stage for Python

[greet-app/Dockerfile](greet-app/Dockerfile) installs the requirements into `/venv` in a build stage and copies only `/venv` into the final image. For pure-Python packages the saving is small. The big win is when a package needs `gcc` to compile: `gcc` stays in the build stage.

## 5. .dockerignore

`docker build` first sends your whole folder (the **build context**) to the builder. A `.dockerignore` file keeps things out:

```text
.git
.env
*.log
__pycache__/
.venv/
Dockerfile
```

```bash
docker build -t greet:2.0 .
#  => transferring context: 2.1kB
```

Without it, `COPY . .` can put your `.env` passwords inside the image.

## 6. Two more tools

```bash
docker build --target build -t hello-go:build .   # stop at the "build" stage
docker history hello-go:2.0                       # every layer and its size
```

## ✅ Your task (about 20 minutes)

1. Build `hello-go:1.0` (single stage) and `hello-go:2.0` (multi-stage). Compare with `docker images`.
2. Run `docker exec -it <container> sh` on 2.0 and read the error.
3. Bonus: change the run stage to `FROM scratch`. Does it still work? Why could an app that calls an HTTPS API fail?
4. Add a `.dockerignore` to greet-app and compare the "transferring context" size.

Solution: [solution.md](solution.md)

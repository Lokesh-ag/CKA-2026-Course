# Day 4: Solution

## 1. Compare sizes

```bash
cd hello-go
docker build -t hello-go:1.0 -f Dockerfile.single .
docker build -t hello-go:2.0 .
docker images hello-go
# hello-go   2.0   ...   ~10MB
# hello-go   1.0   ...   ~900MB
```

Exact sizes depend on the Go and Debian versions, but the difference is always about 90x.

## 2. No shell in distroless

```bash
docker run -d --name web -p 8080:8080 hello-go:2.0
docker exec -it web sh
# OCI runtime exec failed: exec: "sh": executable file not found in $PATH
```

There is no `sh`, `bash`, `ls` or package manager in the image. That is the point.

## 3. Bonus: scratch

```dockerfile
FROM scratch
COPY --from=build /hello /hello
EXPOSE 8080
ENTRYPOINT ["/hello"]
```

It works, because the binary is static and this app makes no outgoing calls.
An app that calls an HTTPS API would fail with a certificate error: `scratch` has no CA certificates in `/etc/ssl/certs`. It also has no time zone data and no non-root user. Distroless static adds exactly those, which is why we use it.

## 4. .dockerignore

```bash
cd ../greet-app
docker build -t greet:2.0 .
#  => transferring context: 2.1kB
```

Remove the `.dockerignore`, create a large file (`fallocate -l 200M big.log` or `mkfile 200m big.log` on macOS), and build again: the context grows to about 200 MB. Put the file back in `.dockerignore` and it disappears.

## Clean up

```bash
docker rm -f web
docker rmi hello-go:1.0 hello-go:2.0 greet:2.0
```

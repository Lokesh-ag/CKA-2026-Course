# Day 1 task: solution

```bash
# 1. Docker works
docker version

# 2. hello-world, then find the exited container
docker run hello-world
docker ps -a                      # STATUS: Exited (0) ...

# 3. nginx on port 8081, named my-web
docker run -d --name my-web -p 8081:80 nginx
curl localhost:8081               # or open http://localhost:8081

# 4. logs, stop, remove
docker logs my-web
docker stop my-web
docker rm my-web

# remove hello-world (use the NAME or CONTAINER ID from docker ps -a)
docker ps -a
docker rm <name-or-id>

# 5. check
docker ps -a                      # only the header line, no containers
```

Shortcut to remove every stopped container: `docker container prune` (it asks for confirmation).

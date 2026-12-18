# Day 2 task: solution

Replace `yourname` with your Docker Hub username.

```bash
cd hello-app

# 1. change the message in app.py, for example:
#    self.wfile.write(b"Hello from Priya!\n")

# 2. build with your username and tag 2.0
docker build -t yourname/hello-app:2.0 .

# 3. run on port 8001 (laptop) -> 8000 (container)
docker run -d --name hello2 -p 8001:8000 yourname/hello-app:2.0
curl localhost:8001

# 4. push
docker login
docker push yourname/hello-app:2.0

# 5. delete locally, then run from Docker Hub
docker rm -f hello2
docker rmi yourname/hello-app:2.0
docker run -d --name hello2 -p 8001:8000 yourname/hello-app:2.0   # "Unable to find image ... locally", then it pulls
curl localhost:8001

# clean up
docker rm -f hello2
```

Common mistakes:
- `denied: requested access to the resource is denied` on push: the name doesn't start with your Docker Hub username, or you aren't logged in.
- `-p 8001:8001` doesn't work: the app listens on 8000 inside the container, so it must be `-p 8001:8000`.

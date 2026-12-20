# Day 5 solution

## 1. Without and with a volume
```bash
docker run --name t1 alpine sh -c 'echo hi > /note.txt'; docker rm t1
docker run --rm alpine cat /note.txt                  # error: file is gone
docker run --rm -v demo:/data alpine sh -c 'echo hi > /data/note.txt'
docker run --rm -v demo:/data alpine cat /data/note.txt   # hi
```

## 2. Bind mount
Run nginx with `-v "$PWD/site":/usr/share/nginx/html:ro`, edit `site/index.html`, `curl localhost:8080` shows the change at once. Try writing inside the container: `docker exec web sh -c 'echo x > /usr/share/nginx/html/x.html'` fails with "Read-only file system" because of `:ro`.

## 3. Default bridge vs your network
- Default bridge: `wget: bad address 'web'`. It works only with the IP from `docker inspect web --format '{{ .NetworkSettings.IPAddress }}'`.
- `appnet`: `wget -qO- http://web2` returns the nginx welcome page. Docker's embedded DNS server (127.0.0.11 inside the container) answers the name.

## 4. visits + redis
After `docker rm -f redis` and a new redis container with `-v redisdata:/data`, the next curl shows the count continuing (for example "Visit number 4"). Without the volume it would restart at 1.

## 5. Bonus
```bash
docker network inspect appnet --format '{{ range .Containers }}{{ .Name }} {{ .IPv4Address }}{{ "\n" }}{{ end }}'
```
You see `visits` and `redis` with addresses like 172.18.0.2/16 and 172.18.0.3/16. The default bridge uses 172.17.0.0/16, so a new network gets the next range.

# Day 7: Why Kubernetes

▶️ **Video:** https://youtu.be/fqweVdO3FQ0 (public Wednesday 6 Jan 2027, 17:00 Berlin)

## What you learn
- The **4 problems** an orchestrator solves once you run many containers on many servers: **scheduling** (where should it run?), **self-healing** (crashes, hangs, dead servers), **scaling** behind one stable address, and **rolling updates** without downtime.
- The big idea: **desired state**. You declare *what* you want (for example `replicas: 3`), and a **reconcile loop** keeps making it true.
- Why Docker's restart policy is not enough: it only helps on one machine.
- Where Kubernetes came from (Google Borg → open-sourced June 2014 → v1.0 and CNCF in July 2015) and what the CKA tests.

## Hands-on (Linux, Mac or Windows with Docker)

### 1. Be the orchestrator

```bash
for i in 1 2 3; do docker run -d --name web$i -p 808$i:80 nginx:1.29; done
docker ps --format "table {{.Names}}\t{{.Status}}"
docker kill web2
docker ps --format "{{.Names}}"      # only web1 and web3, and nothing brings web2 back
```

### 2. Restart policy: help on one machine

```bash
docker rm web2
docker run -d --name web2 --restart always -p 8082:80 nginx:1.29
docker exec web2 nginx -s stop       # the main process exits, like a crash
sleep 3
docker ps --filter name=web2 --format "{{.Names}} {{.Status}}"   # Up 2 seconds
docker inspect -f '{{.RestartCount}}' web2                       # 1
docker rm -f web1 web2 web3
```

### 3. A tiny controller: desired state + a loop

[`keep-desired.sh`](keep-desired.sh) reads the desired number of copies from `desired.txt` and, every 2 seconds, starts or removes containers labelled `app=web` until reality matches.

```bash
chmod +x keep-desired.sh
./keep-desired.sh                     # terminal 1: creates desired.txt with 3, starts 3 containers
```

In a second terminal:

```bash
docker rm -f "$(docker ps -q --filter label=app=web | head -1)"   # watch terminal 1 start a new one
echo 5 | tee desired.txt              # scales up to 5
echo 2 | tee desired.txt              # scales down to 2
```

Clean up: stop the script with Ctrl+C, then

```bash
docker rm -f $(docker ps -aq --filter label=app=web); rm desired.txt
```

## The 4 problems at a glance

| Problem | By hand with Docker | Kubernetes |
|---|---|---|
| Where should it run? | you pick a server | scheduler (Days 17-21) |
| Things crash | restart policy, same machine only | restarts, probes, reschedules (Days 12-13, 23) |
| Scaling + one address | run more, update load balancer | `replicas`, Service, HPA (Days 13, 15, 21) |
| Updates | stop old, start new (downtime) | rolling update + rollback (Day 13) |

## Your task (about 20 minutes)
1. Run 3 nginx containers, kill one, and see that nothing brings it back.
2. Try `--restart always` and check the `RestartCount`.
3. Run `keep-desired.sh`, remove a container, and watch it come back.
4. Change `desired.txt` to 5, then 2, and watch it scale.
5. Write 2 sentences: desired state in your own words.

Solution: [solution.md](solution.md).

⬅️ [Day 6](../Day-06-Docker-to-containerd/) · ➡️ [Day 8: Kubernetes architecture](../Day-08-Kubernetes-Architecture/)

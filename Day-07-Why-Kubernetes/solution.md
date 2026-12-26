# Day 7 solution

## 1. Kill one container
After `docker kill web2`, `docker ps` shows only `web1` and `web3`, and it stays that way. Docker does not watch your containers: you are the orchestrator.

## 2. Restart policy
With `--restart always`, stopping nginx inside the container makes the main process exit, and Docker starts the container again: `docker ps` shows `Up 2 seconds` and `RestartCount` is `1`. Note: `docker kill` or `docker stop` count as a manual stop and do **not** trigger the restart policy. A restart policy cannot move a container to another server, keep N copies across machines, or roll out a new version.

## 3. keep-desired.sh
Output looks like this (times differ):

```text
18:16:45 running=0 desired=3: starting one
18:16:47 running=1 desired=3: starting one
18:16:49 running=2 desired=3: starting one
18:16:52 running=2 desired=3: starting one   # after you removed one
```

## 4. Scaling
`echo 5 | tee desired.txt` makes the loop start 2 more (one per loop), `echo 2 | tee desired.txt` makes it remove 3.

## 5. Desired state (example answer)
"I write down what I want, for example 3 copies of nginx, instead of the commands to get there. A controller compares that with what is really running, again and again, and fixes any difference."

Tested 26 Dec 2026 with Docker 29.9 and nginx:1.29.

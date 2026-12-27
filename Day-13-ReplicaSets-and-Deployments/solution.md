# Day 13 solution

## 1. Three levels
```text
$ kubectl get deploy,rs,pods -l app=web
NAME                  READY   UP-TO-DATE   AVAILABLE
deployment.apps/web   3/3     3            3
NAME                             DESIRED   CURRENT   READY
replicaset.apps/web-6f9bcdc979   3         3         3
NAME                       READY   STATUS
pod/web-6f9bcdc979-2mvbw   1/1     Running
...
```
The hash in the names is the `pod-template-hash` label. `ownerReferences[0].kind` is `ReplicaSet`.

## 2. Heal and scale
After `kubectl delete pod ...` there are still 3 pods, one only seconds old. `kubectl scale deployment web --replicas=5` changes the replica count of the ReplicaSet, which adds 2 pods.

## 3. Rolling update
```text
$ kubectl set image deployment/web nginx=nginx:1.29
$ kubectl get rs -l app=web
NAME             DESIRED   CURRENT   READY
web-689b9bdbdd   5         5         5
web-6f9bcdc979   0         0         0
```

## 4. Bad tag and undo
```text
$ kubectl set image deployment/web nginx=nginx:1.999
$ kubectl get deploy web
NAME   READY   UP-TO-DATE   AVAILABLE
web    4/5     3            4
$ kubectl rollout undo deployment/web
$ kubectl get deploy web -o jsonpath='{..image}'
nginx:1.29
```
With 5 replicas, `maxUnavailable` 25% allows only 1 missing pod, so 4 old pods keep serving.

## 5. Broken cluster (namespace day13)

**api:** `kubectl get pods -n day13` shows new pods in `ErrImagePull` / `ImagePullBackOff`; describe says image `nginx:1.29-alpine-slim-x` was not found. `kubectl rollout history deploy/api -n day13` shows 3 revisions: 1 = nginx:1.28, 2 = nginx:1.29, 3 = the bad tag. The last working version is revision 2:
```bash
kubectl -n day13 rollout undo deployment/api
```

**shop:** pods are `Pending`; the events say `0/3 nodes are available: ... 2 Insufficient cpu`. The pod template asks for 24 CPUs:
```bash
kubectl -n day13 set resources deployment/shop --requests=cpu=100m,memory=64Mi
```
Unlike a bare pod, a Deployment's template can be changed: it rolls out new pods for you.

```text
$ kubectl get deploy -n day13 -o wide
NAME   READY   UP-TO-DATE   AVAILABLE   IMAGES
api    4/4     4            4           nginx:1.29
shop   3/3     3            3           nginx:1.29
$ kubectl delete namespace day13
```

Tested 27 Dec 2026 on kind with Kubernetes v1.37.0 (3 nodes).

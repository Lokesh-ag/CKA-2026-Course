# Day 11 solution

## 1-2. Pod and status
```text
$ kubectl apply -f pod.yaml
pod/hello created
$ kubectl get pod hello -o jsonpath='{.status.phase}'
Running
```
`-o yaml` shows `status:` at the end, with `phase`, `podIP`, `hostIP` and `containerStatuses`.

## 3-4. Deployment and diff
```bash
kubectl create deployment web2 --image=nginx:1.29 --replicas=3 --dry-run=client -o yaml | tee web2.yaml
kubectl apply -f web2.yaml
sed -i 's/replicas: 3/replicas: 4/' web2.yaml
kubectl diff -f web2.yaml      # shows -  replicas: 3  /  +  replicas: 4
kubectl apply -f web2.yaml     # deployment.apps/web2 configured
```

## 5. The broken files

| File | Error | Fix |
|---|---|---|
| `tab.yaml` | `yaml: line 4: found character that cannot start any token` | line 4 starts with a tab: replace it with 2 spaces |
| `indent.yaml` | `yaml: line 9: mapping values are not allowed in this context` | `imagePullPolicy` has one space too many: line it up with `image` |
| `typo.yaml` | `strict decoding error: unknown field "spec.containers[0].imagee"` | `imagee` → `image` |

The first two are parsing errors (kubectl can't read the file, so it gives a line number). The third reaches the API server, which checks every field name.

Clean up:
```bash
kubectl delete pod hello broken-tab broken-indent broken-typo --ignore-not-found
kubectl delete deployment web2
```

Tested 27 Dec 2026 on kind with Kubernetes v1.37.0.

# Sprint 02 — Pods: The Atomic Unit — Notes
**Cluster:** orion  |  **Scenario:** Developer needs a test nginx pod to validate network connectivity

## The Scenario
Create, inspect, exec into, read logs from, and delete a pod — all imperatively — under 4 minutes.

## What I Did
- `kubectl run nginx-test --image=nginx --port=80` — created bare pod
- Immediately ran `kubectl get pod nginx-test -o yaml` unprompted — spotted no ownerReferences (standalone pod)
- `kubectl describe pod nginx-test` — read Events: Scheduled → Pulling → Pulled → Created → Started
- `kubectl logs nginx-test` — nginx startup log
- `kubectl exec -it nginx-test -- /bin/bash` — got shell, ran `curl localhost`, `hostname`, `cat /etc/resolv.conf`
- Created `nginx-test-2` independently to test pod-to-pod connectivity by IP
- Deleted `nginx-test`, recreated it — new IP assigned, nginx-test-2 could no longer reach old IP
- Speed round: full cycle in 3 min using `--force --grace-period=0`

## Where I Got Stuck
Nothing blocked — explored beyond the task requirements.

## What Clicked
- `ownerReferences` in pod YAML = the chain back to ReplicaSet → Deployment. Absent on bare pods.
- Hotel analogy: pod IP = room number, CoreDNS = reception, resolv.conf = the instruction card by the phone.
- Ephemeral IPs proved live: delete + recreate = new IP. Old connections break. This is WHY Services exist.

## Exam Conditions Check
- Would I finish this in 7 min in the exam? Yes — 3 min in speed round.
- What would have made me faster? Nothing — sequence was clean.

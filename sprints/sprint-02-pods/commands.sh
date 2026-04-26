#!/bin/bash
# Sprint 02 — Pods: The Atomic Unit
# Cluster: orion
# Goal: create, inspect, exec into, log, and delete a pod imperatively

# === Create ===

# why: create a bare pod imperatively — fastest way on the exam
# what I saw: pod/nginx-test created
kubectl run nginx-test --image=nginx --port=80

# why: generate YAML scaffold without creating anything — critical exam technique
# what I saw: full pod spec YAML printed to stdout, no ownerReferences
kubectl run nginx-test --image=nginx --port=80 --dry-run=client -o yaml

# === Inspect ===

# why: verify Running status and get pod IP
# what I saw: 10.244.0.12, node orion-control-plane, READY 1/1
kubectl get pod nginx-test -o wide

# why: read the full pod lifecycle — Events section shows scheduler + kubelet steps
# what I saw: Scheduled → Pulling → Pulled → Created → Started
kubectl describe pod nginx-test

# why: read pod spec K8s generated — no ownerReferences = standalone bare pod
# what I saw: spec matches what was given, no ownerReferences field
kubectl get pod nginx-test -o yaml

# === Logs ===

# why: read what the application printed to stdout
# what I saw: nginx startup sequence, workers started
kubectl logs nginx-test

# why: when pod is restarting, --previous shows the DEAD container's last output
# use this first when diagnosing CrashLoopBackOff
kubectl logs nginx-test --previous

# why: stream logs live (follow mode)
kubectl logs nginx-test -f

# === Exec ===

# why: get interactive shell inside the running container
# what I saw: root@nginx-test prompt
kubectl exec -it nginx-test -- /bin/bash
# inside: curl localhost       → nginx HTML response (container network works)
# inside: hostname             → nginx-test (pod name = hostname)
# inside: cat /etc/resolv.conf → nameserver 10.96.0.10 = CoreDNS ClusterIP

# === Pod-to-pod connectivity test ===

# why: prove pods can reach each other by IP within the cluster
# what I saw: nginx-test-2 could curl nginx-test IP directly
kubectl run nginx-test-2 --image=nginx --port=80
kubectl exec -it nginx-test-2 -- curl http://10.244.0.12   # nginx-test IP

# why: prove IP ephemerality — delete and recreate = new IP, old connections break
# this is WHY Services exist (Sprint 05)
kubectl delete pod nginx-test --force --grace-period=0
kubectl run nginx-test --image=nginx --port=80
kubectl get pods -o wide   # new IP assigned: 10.244.0.14

# === Delete ===

# why: fast delete — skip 30s graceful shutdown period
# exam essential: saves time on every cleanup
kubectl delete pod nginx-test --force --grace-period=0
kubectl delete pod nginx-test nginx-test-2 --force --grace-period=0

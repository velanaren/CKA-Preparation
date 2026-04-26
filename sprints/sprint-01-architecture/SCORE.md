# Sprint 01 — K8s Architecture + KinD + kubectl Fundamentals
**Score:** 17/20  (Concept: 8/10 | Execution: 8/10 | Speed: +1)
**Date:** 2026-04-26
**Duration:** Approx 25 min
**Cluster:** orion

---

## What You Got Right
- Named all 4 control plane components with accurate one-line roles
- Identified etcd as the critical single point of truth ("if this is gone, cluster is gone")
- Nailed the reconciliation loop in plain language — desired vs actual, self-healing on node failure
- Unprompted: correctly identified API server, controller manager, and scheduler as stateless

## What You Missed
- **Capacity vs Allocatable**: Allocatable subtracts OS/kubelet reservations — NOT currently running pods. Running pods consume *from* the Allocatable pool but don't change the Allocatable number itself.
- **Control plane taint**: Real kubeadm clusters have `node-role.kubernetes.io/control-plane:NoSchedule` on the control plane node. KinD removes it for single-node clusters. Comes up in Sprint 11 and 14.
- **API server + etcd relationship**: API server is the ONLY component with direct etcd read/write access. Scheduler, controller manager, and kubelet all go through the API server — never etcd directly.

## Exam Technique Note
On `kubectl describe node`, go to the Events section at the bottom first — it's the fastest signal when a node is NotReady. Then work up through Conditions.

## Carry Forward
Scheduler *assigns* pods to nodes. kubelet *runs* them. Two different components, two different responsibilities. Sprint 02 is about what the kubelet actually creates — Pods.

## What This Teaches About Production Systems
etcd is the cluster's only stateful component. In production, etcd runs as a 3 or 5 node cluster for HA — if the majority of etcd nodes go down, the entire Kubernetes cluster stops accepting state changes. This is why etcd backup (Sprint 15) is one of the highest-weight CKA exam topics: a DBA who can't restore the database is a DBA without a job.

## CHEATSHEET Items Added This Sprint
- `kind create/delete cluster --name`
- `kubectl get pods -A`, `kubectl get nodes -o wide`
- `kubectl describe node [name]`
- `kubectl cluster-info`

## Break-Fix
Unlocked: Yes
Attempted: Yes
Result: 9/10

**What she did:** Simulated the failure herself — stopped kubelet via `docker exec` into the KinD node, observed NotReady + Pending state, correctly traced the pod lifecycle chain (API server → etcd → controller manager → scheduler → kubelet stopped here), restarted kubelet, verified recovery.

**Gap:** In a real scenario the cause is unknown. Missing commands: `kubectl describe node` (Conditions + last heartbeat) and `journalctl -u kubelet | tail -20` (error log inside the node). These are the two commands that identify WHY kubelet stopped.

**Key insight highlighted:** Old pods stayed Running while kubelet was stopped — containerd keeps containers alive independently of kubelet. kubelet manages lifecycle; containerd runs the containers.

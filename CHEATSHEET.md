# CHEATSHEET.md — CKA Personal Exam Reference
*Built sprint by sprint. Claude appends after every sprint. Never removed.*
*Review this file before every mock exam and on exam day morning.*

---

## KinD Cluster Management — Sprint 01

**Create / delete a named cluster:**
```bash
kind create cluster --name orion
kind delete cluster --name orion
kind get clusters
```
**When to use:** Sprint 01 setup and any time you need a fresh local cluster.
**Common mistake:** Forgetting `--name` — KinD creates a cluster called `kind` by default and overwrites your context.

---

## Cluster Exploration — Sprint 01

**See all system pods (control plane components):**
```bash
kubectl get pods -n kube-system
kubectl get pods -A          # all namespaces
```

**Full node status (Conditions, Capacity, running pods, Events):**
```bash
kubectl describe node [node-name]
```

**Control plane endpoint:**
```bash
kubectl cluster-info
```

**When to use:** First thing when investigating a NotReady node or unexpected cluster behaviour.
**Common mistake:** Reading `describe node` top-down — go to the Events section at the bottom first.

---

## Control Plane Components — Sprint 01

| Component | Role | Stateless? |
|-----------|------|------------|
| kube-apiserver | Single entry point — all components go through it; only component that reads/writes etcd | Yes |
| etcd | Key-value store — entire cluster state lives here | **No** |
| kube-scheduler | Assigns pods to nodes (filter + score) | Yes |
| kube-controller-manager | Reconciliation loop — watches desired vs actual, creates/deletes objects to match | Yes |
| kubelet | Node agent — actually runs pods on the node | Yes |
| kube-proxy | Manages iptables/ipvs rules for Service traffic on each node | Yes |

**Key rule:** API server is the ONLY component with direct etcd access. All others go through the API server.

---

## Exam Shell Setup — Sprint 04

**Run at the start of every exam/mock:**
```bash
alias k=kubectl
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"
source <(kubectl completion bash)
complete -o default -F __start_kubectl k
```

**When to use:** First 60 seconds of any exam session.
**Common mistake:** Forgetting to source completion — tab won't work with `k` alias.

---

## Context + Namespace Switching — Sprint 04

**Switch cluster context:**
```bash
kubectl config use-context [context-name]
kubectl config get-contexts
kubectl config current-context
```

**Set default namespace for current context:**
```bash
kubectl config set-context --current --namespace=[namespace]
```

**When to use:** Before every exam question — verify context matches what the question specifies.
**Common mistake:** Answering a question in the wrong cluster. Silent failure. Zero credit.

---

## Pods — Sprint 02

**Create a pod imperatively:**
```bash
kubectl run [name] --image=[image] --port=[port]
```

**Generate YAML without creating (exam essential):**
```bash
kubectl run [name] --image=[image] --dry-run=client -o yaml
kubectl run [name] --image=[image] --dry-run=client -o yaml > pod.yaml
```
**When to use:** Any time you need a YAML scaffold fast. Faster than writing from scratch.
**Common mistake:** Forgetting `--dry-run=client` — without it the pod is created, not just printed.

---

**Fast delete:**
```bash
kubectl delete pod [name] --force --grace-period=0
```
**When to use:** Every cleanup on the exam. Saves 30 seconds per delete.

---

**Logs:**
```bash
kubectl logs [pod]               # current container stdout
kubectl logs [pod] --previous    # dead container's last output — use for CrashLoopBackOff
kubectl logs [pod] -f            # stream live
kubectl logs [pod] -c [container] # multi-container pod — specify which container
```
**Common mistake:** Reading current logs when pod is restarting. `--previous` shows WHY it crashed.

---

**Exec into a pod:**
```bash
kubectl exec -it [pod] -- /bin/bash
kubectl exec -it [pod] -c [container] -- /bin/bash   # multi-container
```

---

**Pod lifecycle states:**

| Status | Meaning |
|--------|---------|
| `Pending` | Scheduled but not started — image pulling or node assignment in progress |
| `Running` | At least one container running |
| `CrashLoopBackOff` | Container starts, crashes, K8s retries with exponential backoff |
| `ImagePullBackOff` | Image can't be pulled — tag wrong, registry auth missing |
| `OOMKilled` | Container exceeded memory limit — kernel killed it |
| `Completed` | All containers exited 0 (Job pods) |

---

**Key pod facts:**
- Bare pod (`kubectl run`) = no ownerReferences = mortal. Dies and stays dead.
- Deployment pod = ownerReferences chain to ReplicaSet → Deployment = self-healing.
- Pod IP is ephemeral — changes on every restart. Never connect to pods by IP in production.
- `hostname` inside a pod = pod name.
- `/etc/resolv.conf` nameserver = CoreDNS ClusterIP (10.96.0.10 by default).

---

## Deployments — Sprint 03

**Create a Deployment imperatively:**
```bash
kubectl create deployment [name] --image=[image] --replicas=[n] -n [namespace]
```
**When to use:** Any time you need a self-healing workload. Faster than writing YAML.
**Common mistake:** Using `kubectl run` for production workloads — run creates a bare pod, no ReplicaSet, no self-healing.

---

**Update the image (rolling update):**
```bash
kubectl set image deployment/[name] [container-name]=[new-image] -n [namespace]
```
**When to use:** Deploy a new version. Triggers a rolling update automatically.
**Common mistake:** Getting the container name wrong. Check `kubectl describe deployment` to find the container name before running set image.

---

**Watch a rolling update / confirm completion:**
```bash
kubectl rollout status deployment/[name] -n [namespace]
```

---

**See revision history:**
```bash
kubectl rollout history deployment/[name] -n [namespace]
```

---

**Rollback:**
```bash
kubectl rollout undo deployment/[name] -n [namespace]               # → previous revision
kubectl rollout undo deployment/[name] --to-revision=[N] -n [ns]   # → specific revision
```
**When to use:** Bad deploy detected. Run `rollout history` first to confirm target revision.
**Common mistake:** Assuming undo goes back to the original image. It goes to the PREVIOUS revision. Use `--to-revision=N` for anything older.

---

**Scale:**
```bash
kubectl scale deployment [name] --replicas=[n] -n [namespace]
```

---

**Rolling update mechanics (exam knowledge):**
- Default strategy: `RollingUpdate` — `maxUnavailable: 25%`, `maxSurge: 25%`
- With 3 replicas: 0 unavailable, 1 surge → always 3 running, briefly 4 during update
- Each image update creates a NEW ReplicaSet. Old RS preserved at 0 replicas — rollback just scales it back up.
- Deployment → ReplicaSet → Pods (ownership chain). Never manage ReplicaSets directly.

---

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

*(Entries added here after each sprint)*

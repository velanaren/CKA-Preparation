# Sprint 01 — K8s Architecture + KinD — Notes
**Cluster:** orion  |  **Scenario:** Explore a fresh KinD cluster, map every control plane component

## The Scenario
Stand up a KinD cluster named `orion`. Identify and explain every control plane component from the running system pods. Understand what each component does and how they connect.

## What I Did
- Deleted existing `cka` KinD cluster, created fresh `orion` cluster
- `kubectl get pods -n kube-system` — identified all 7 system pods
- `kubectl cluster-info` — located the API server endpoint
- `kubectl get nodes -o wide` — observed single control-plane node, containerd runtime, arm64 arch
- `kubectl get namespaces` — identified 5 namespaces including `local-path-storage` (KinD's storage provisioner)
- `kubectl describe node orion-control-plane` — read Conditions, Capacity, Allocatable, Non-terminated Pods
- `kubectl config get-contexts` + `current-context` — confirmed `kind-orion` context active

## Where I Got Stuck
- Capacity vs Allocatable distinction: initially thought Allocatable subtracted currently running pods.
  Correction: Allocatable = Capacity minus OS/kubelet reservations. Running pod usage is separate.

## What Clicked
- The Autosys analogy: master daemon (control plane) + agents (kubelet on each node). Kubernetes never says "I ran that job" — it says "I want this state, forever."
- etcd is the only stateful component. Everything else is stateless — they can be restarted freely. etcd cannot.
- API server is the single gateway to etcd. No other component talks to etcd directly.

## Exam Conditions Check
- Would I finish this in 20 min in the exam? Yes — completed in ~25 min including note-taking
- What would have made me faster? Less time reading `describe node` output — in the exam, go straight to Events first

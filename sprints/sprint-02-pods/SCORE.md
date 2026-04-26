# Sprint 02 — Pods: The Atomic Unit
**Score:** 19/20  (Concept: 9/10 | Execution: 9/10 | Speed: +1)
**Date:** 2026-04-26
**Duration:** Approx 30 min
**Cluster:** orion

---

## What You Got Right
- Explained the colocation problem unprompted — why pods exist (containers on different nodes = broken app)
- Bare pod vs managed pod distinction with the "contract/desired state" framing
- Self-initiated nginx-test-2 experiment to prove pod IP ephemerality — connected directly to why Services exist
- Speed round in 3 min vs 4 min target. Fast delete (`--force --grace-period=0`) used correctly.

## What You Missed
- **Pod lifecycle states**: Pending → Running → Succeeded / Failed / CrashLoopBackOff / OOMKilled. These exact status strings appear in exam questions — know what each one means.
- **`kubectl logs --previous`**: When a pod is restarting, current logs show the new container starting up. `--previous` shows the dead container's last output — the actual crash reason. This is the most important log command for debugging.

## Exam Technique Note
When a pod is restarting: `kubectl logs [pod] --previous` first. That's the dead container's last words. Current logs show a fresh start, not the crash.

## Carry Forward
Pod IPs are ephemeral — you proved it yourself. Sprint 05 (Services) is entirely about solving that problem. You already understand the why before the sprint starts.

## What This Teaches About Production Systems
Running workloads as bare pods in production is the equivalent of running a critical Autosys job with no restart policy and no alerting. When the server reboots, the job is gone and nobody knows. In Kubernetes, every production workload lives inside a Deployment (or StatefulSet, DaemonSet) — never a bare pod. The pod is an implementation detail, not the unit you manage.

## CHEATSHEET Items Added This Sprint
- `kubectl run` imperative syntax with `--dry-run=client -o yaml`
- `kubectl logs --previous`
- `kubectl exec -it [pod] -- /bin/bash`
- `kubectl delete pod --force --grace-period=0`
- Pod lifecycle states table

## Break-Fix
Unlocked: Yes
Attempted: Yes
Result: 10/10

**What she did:** Diagnosed typo in image name (`ngnix` vs `nginx`) from Events output. Fixed with `kubectl set image pod/debug-pod debug-pod=nginx` without deleting the pod. Verified Running status. Proactively named two alternative fix methods: `kubectl edit` and `kubectl patch`.

**Key insight:** Events are cumulative — old failure events remain after a fix. Always verify with `kubectl get pods` status, not Events alone.

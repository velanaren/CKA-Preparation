# Sprint 03 — Deployments
**Score:** 19/20  (Concept: 9/10 | Execution: 9/10 | Speed: +1)
**Date:** 2026-04-26
**Duration:** Approx 25 min (speed round completed in 5 min vs 8 min target)
**Cluster:** orion

---

## What You Got Right
- Correctly explained the Deployment → ReplicaSet → Pods ownership chain
- "Rollback as a pointer" — identified that `rollout undo` reactivates an old ReplicaSet rather than rebuilding. Backed it up with actual `OldReplicaSets` output.
- Rolling update mechanics: described the one-up-one-down sequence correctly and explained 25% maxSurge / maxUnavailable math (min 3, max 4 pods during update)
- Speed round: 5 minutes vs 8 minute target. 3 minutes of exam buffer.

## What You Missed
- Didn't state explicitly that each image version creates a NEW ReplicaSet — you showed it in output but didn't name the mechanism. On the exam, knowing why rollback is instant (not just that it is) scores full marks.
- Ran `rollout undo` immediately without pausing to observe the broken pods (ImagePullBackOff). In the real exam a question may ask you to identify the failure mode before fixing — always verify the symptom first.
- `rollout undo` goes to PREVIOUS revision, not original. Use `--to-revision=N` when the target is specific.

## Exam Technique Note
Run `kubectl rollout history deployment/[name]` before `rollout undo` when the question specifies a target version. Undo without `--to-revision` only goes one step back — if the question wants revision 1, you need the flag.

## Carry Forward
Deployments use `app=api-server` label selectors to own their pods. Sprint 05 Services use the same selector mechanism to route traffic to those same pods. The label is the glue — same concept, two different objects using it.

## What This Teaches About Production Systems
Rolling updates with `maxUnavailable: 0` are the safest zero-downtime deployment strategy for stateless workloads. The preserved-ReplicaSet rollback mechanism means you can recover from a bad deploy in seconds without any re-build — this is why teams can deploy to production multiple times a day. The trade-off: old ReplicaSets accumulate and consume API server storage; `revisionHistoryLimit` in the Deployment spec controls how many are kept (default: 10).

## CHEATSHEET Items Added This Sprint
- `kubectl create deployment` with `--replicas`
- `kubectl set image deployment/[name] [container]=[image]`
- `kubectl rollout status/history/undo` with and without `--to-revision`
- `kubectl scale deployment`
- Rolling update mechanics: maxSurge/maxUnavailable math, ReplicaSet preservation

## Break-Fix
Unlocked: Yes
Attempted: Yes
Result: 10/10 — nodeSelector mismatch diagnosed from FailedScheduling event. Fixed with rollout undo. Named two alternative fixes (label node, patch nodeSelector to null). Bonus: caught a flaw in the scenario description and correctly explained rolling update stall mechanics (maxUnavailable=0, old RS stays at 3 while new pod Pending).

# Sprint 03 — Deployments — Notes
**Cluster:** orion  |  **Scenario:** api-server Deployment needs 3 replicas, image update, and rollback before users notice

## The Scenario
The payments team ran a bare `kubectl run` last sprint. Pod died, nothing restarted it. Task: do it properly with a Deployment — 3 replicas, then simulate an image update and a bad deploy requiring rollback.

## What I Did
- Created namespace `api`
- Created Deployment with 3 replicas on nginx:1.24
- Observed all 3 pods Running, watched the ReplicaSet created
- Updated image to nginx:1.25 — watched rolling update with `rollout status`
- Checked `rollout history` — saw REVISION 1 and 2
- Deployed broken image tag — ran `rollout undo` immediately
- Confirmed recovery with `rollout status` and `describe deployment`
- Speed round: deleted everything, rebuilt full sequence in 5 min

## Where I Got Stuck
No blockers. Speed round executed clean from memory.

## What Clicked
The "pointer" model for rollback: old ReplicaSets preserved at 0 replicas, rollback just scales the previous one back up. Seeing `OldReplicaSets: api-server-7d46df466 (0/0)` in the describe output made it concrete — the old RS is still there, just dormant.

Also: the rolling update Events log in `describe deployment` made the one-up-one-down mechanic visible:
- ScalingReplicaSet new from 0 to 1
- ScalingReplicaSet old from 3 to 2
- ScalingReplicaSet new from 1 to 2
- ScalingReplicaSet old from 2 to 1
...and so on.

## Exam Conditions Check
- Would I finish this in 10 min in the exam? Yes — speed round was 5 min
- What would have made me faster? Already fast. Remember `--to-revision=N` for targeted rollbacks.

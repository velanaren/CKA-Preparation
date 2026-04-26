#!/bin/bash
# Sprint 03 — Deployments: Desired State + Rolling Updates + Rollbacks
# Cluster: orion
# Goal: Create a self-healing Deployment, perform a rolling update, rollback a bad deploy

# === Setup ===

# why: namespace isolates the api team's workloads from default
# what I saw: namespace created immediately
kubectl create namespace api

# === Create the Deployment ===

# why: Deployment creates a ReplicaSet which keeps 3 pods running at all times
# what I saw: deployment.apps/api-server created — 3 pods came up in ~30s
kubectl create deployment api-server --image=nginx:1.24 --replicas=3 -n api

# why: verify all 3 pods reached Running state
# what I saw: 3 pods, all 1/1 Running, all on orion-control-plane
kubectl get pods -n api -o wide

# why: see the ReplicaSet the Deployment created — note the hash suffix matches pod names
# what I saw: DESIRED=3 CURRENT=3 READY=3
kubectl get rs -n api

# === Rolling Update ===

# why: update the image — triggers a rolling update (new RS created, old RS scaled down)
# what I saw: deployment.apps/api-server image updated
kubectl set image deployment/api-server nginx=nginx:1.25 -n api

# why: watch the update progress — shows one-up-one-down sequence
# what I saw: "1 out of 3 new replicas have been updated" → "successfully rolled out"
kubectl rollout status deployment/api-server -n api

# why: see revision history — REVISION 1 = nginx:1.24, REVISION 2 = nginx:1.25
# what I saw: two revisions, CHANGE-CAUSE <none> (no --record flag used)
kubectl rollout history deployment/api-server -n api

# why: describe shows the full rolling update event log — makes the mechanic visible
# what I saw: ScalingReplicaSet events showing old RS scaled 3→2→1→0, new RS scaled 0→1→2→3
kubectl describe deployment api-server -n api

# === Simulate Bad Deploy + Rollback ===

# why: simulate a bad image tag being pushed to production
# what I saw: deployment image updated — pods would enter ImagePullBackOff
kubectl set image deployment/api-server nginx=nginx:broken-tag -n api

# why: roll back to the previous revision (nginx:1.25) — reactivates the old ReplicaSet
# what I saw: deployment.apps/api-server rolled back
kubectl rollout undo deployment/api-server -n api

# why: confirm all 3 pods are healthy after rollback
# what I saw: "deployment api-server successfully rolled out"
kubectl rollout status deployment/api-server -n api

# === Key variants to remember for exam ===

# Rollback to a specific revision (not just previous):
# kubectl rollout undo deployment/api-server --to-revision=1 -n api

# Scale independently of the Deployment image:
# kubectl scale deployment api-server --replicas=5 -n api

# === Cleanup ===
kubectl delete deployment api-server -n api
kubectl delete namespace api

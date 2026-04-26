#!/bin/bash
# Sprint 01 — K8s Architecture + KinD + kubectl Fundamentals
# Cluster: orion
# Goal: Explore the cluster, identify all control plane components, understand kubectl config

# === Cluster Setup ===

# why: delete old cluster before creating the sprint-specific named cluster
# what I saw: cluster deleted cleanly
kind delete cluster --name cka

# why: create the cluster named orion per the curriculum convention
# what I saw: cluster created, control plane running in ~30s
kind create cluster --name orion

# === Exploring the Cluster ===

# why: verify the node is Ready and see the container runtime
# what I saw: orion-control-plane, Ready, containerd://2.2.0, arm64
kubectl get nodes -o wide

# why: see every pod running across all namespaces — the full picture
# what I saw: etcd, kube-apiserver, kube-scheduler, kube-controller-manager, coredns x2, kindnet, kube-proxy
kubectl get pods -n kube-system

# why: confirm where the API server is listening
# what I saw: https://127.0.0.1:50895 — local port-forwarded by KinD
kubectl cluster-info

# why: see all namespaces — what logical partitions exist by default
# what I saw: default, kube-system, kube-public, kube-node-lease, local-path-storage
kubectl get namespaces

# why: full node status — Conditions, Capacity, Allocatable, running pods, events
# what I saw: Taints: <none> (KinD removes control-plane taint for single-node),
#             Capacity = Allocatable (no OS reservation in KinD)
kubectl describe node orion-control-plane

# === kubectl Config ===

# why: list all clusters/users/contexts in kubeconfig
# what I saw: docker-desktop and kind-orion contexts available
kubectl config get-contexts

# why: confirm which cluster commands are running against
# what I saw: kind-orion
kubectl config current-context

# why: switch context (critical exam skill — wrong context = zero credit)
kubectl config use-context kind-orion

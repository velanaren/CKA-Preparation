# EXAM_SETUP.md — First 60 Seconds of the CKA Exam
*Run these commands the moment the exam terminal opens. Every time.*
*Practice this at the start of every sprint from Sprint 04 onwards.*

---

## Step 1 — Shell Aliases (30 seconds)

Run this block exactly:

```bash
alias k=kubectl
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"
source <(kubectl completion bash)
complete -o default -F __start_kubectl k
```

**What each line does:**
- `alias k=kubectl` — saves 7 keystrokes per command. Over 17 questions, this is minutes.
- `export do` — `k create deployment nginx --image=nginx $do` generates YAML without applying
- `export now` — `k delete pod stuck-pod $now` force-deletes without waiting 30 seconds
- `source <(kubectl completion bash)` — tab completion for kubectl
- `complete ... k` — tab completion works with the `k` alias too

---

## Step 2 — Verify Context (10 seconds)

```bash
kubectl config get-contexts
kubectl config current-context
```

**Why:** Every question specifies which cluster to use. Confirm you're on the right one before every task.

---

## Step 3 — Check the exam notepad

The CKA exam provides a notepad. Write this at the top before question 1:

```
Context switch: kubectl config use-context [name]
Namespace switch: kubectl config set-context --current --namespace=[ns]
Generate YAML: k [command] $do
Force delete: k delete pod [name] $now
Verify: k get [resource] -n [ns]
```

This stays visible the whole exam. No searching for commands you blanked on.

---

## Step 4 — kubernetes.io Bookmarks

Have these tabs open before the exam starts. You're allowed to use them.

| Page | URL path | When you need it |
|------|----------|------------------|
| kubectl Cheat Sheet | `/docs/reference/kubectl/cheatsheet/` | Imperative command syntax |
| Configure Pods (env, volumes) | `/docs/tasks/configure-pod-container/` | ConfigMap/Secret consumption patterns |
| RBAC | `/docs/reference/access-authn-authz/rbac/` | Role/RoleBinding YAML |
| Network Policies | `/docs/concepts/services-networking/network-policies/` | NetworkPolicy YAML (always complex) |
| PV/PVC | `/docs/concepts/storage/persistent-volumes/` | Access modes, reclaim policies |
| etcd backup | `/docs/tasks/administer-cluster/configure-upgrade-etcd/` | Exact etcdctl command |
| kubeadm upgrade | `/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/` | Exact upgrade sequence |

**Navigation rule:** If you can't find the page in 30 seconds, go to the cheat sheet. If the cheat sheet doesn't have it, look in the task you're doing. Never spend more than 60 seconds searching docs for syntax — that's what the CHEATSHEET.md practice was for.

---

## Reminder: What NOT to do

- Don't switch to a new question mid-task. Finish or explicitly skip.
- Don't redo a question you already answered unless you have time at the end.
- Don't spend more than 12 minutes on a single question. Flag it and move on.
- Don't forget to switch cluster context. Verify it for every single question.

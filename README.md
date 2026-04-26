# CKA Prep — Certified Kubernetes Administrator

45-day sprint-based program to pass the CKA exam. Every session is a timed, incident-framed scenario on a named cluster — no lectures, no theory without practice. The exam is 2 hours, ~17 live terminal questions. This program trains for that reality.

**Exam target:** ~2026-06-06 | **Started:** 2026-04-22 | **Current sprint:** 04

---

## Score History

| Sprint | Topic | Score | Break-Fix | Date |
|--------|-------|-------|-----------|------|
| 01 | K8s Architecture + KinD + kubectl Fundamentals | 17/20 | 9/10 | 2026-04-26 |
| 02 | Pods: The Atomic Unit | 19/20 | 10/10 | 2026-04-26 |
| 03 | Deployments: Desired State + Rolling Updates + Rollbacks | 19/20 | 10/10 | 2026-04-26 |

---

## Directory Structure

```
cka-prep/
├── README.md               # This file — score history and project overview
├── CLAUDE.md               # Project contract — roles, sprint rules, scoring protocol (never modified)
├── SPRINTS.md              # Full 22-sprint curriculum with teaching notes for every sprint (never modified)
├── CHEATSHEET.md           # Cumulative exam reference — appended after every sprint, reviewed on exam day
├── PROGRESS.md             # Detailed score history, phase tracker, streak, weak areas
├── EXAM_SETUP.md           # First-60-seconds exam setup — aliases, context check, notepad template
└── sprints/
    └── sprint-XX-topic/
        ├── SCORE.md        # Sprint score breakdown — what was right, what was missed, exam technique note
        ├── notes.md        # Session notes — scenario, commands run, where I got stuck, what clicked
        ├── commands.sh     # Every command run with why/what-I-saw comments — the reusable reference
        └── manifests/      # YAML files written during the sprint (Vela writes these, not the coach)
```

### File purposes at a glance

| File | Updated by | When |
|------|-----------|------|
| `CHEATSHEET.md` | Coach | After every sprint — cumulative, never removed |
| `PROGRESS.md` | Coach | After every sprint — scores, streak, phase status |
| `SCORE.md` | Coach | End of each sprint |
| `notes.md` | Coach | End of each sprint |
| `commands.sh` | Coach | End of each sprint |
| `manifests/` | Vela | During the sprint |

---

## Curriculum at a Glance

| Phase | Sprints | Theme |
|-------|---------|-------|
| 1 — Foundation | 01–04 | Architecture, Pods, Deployments, Namespaces |
| 2 — Core Workloads | 05–09 | Services, ConfigMaps, RBAC, Jobs, Multi-container Pods |
| 3 — Storage + Scheduling | 10–13 | PVCs, Taints, Resource Quotas, Ingress, NetworkPolicies |
| 4 — Cluster Operations | 14–17 | kubeadm install, etcd backup, cluster upgrade, certificates |
| 5 — Troubleshooting Gauntlet | 18–20 | App failures, cluster component failures, networking failures |
| 6 — Final Prep | 21–22 | killer.sh mock exams + gap analysis |

**CKA exam domain weights:** Troubleshooting 30% · Cluster Architecture 25% · Services & Networking 20% · Workloads 15% · Storage 10%

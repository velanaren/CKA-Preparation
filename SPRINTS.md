# SPRINTS.md — CKA Prep Curriculum
*All 22 sprints across 6 phases. Full teaching context for every sprint.*
*Static reference — never modified during learning.*

---

## Curriculum Design Philosophy

The CKA exam is 2 hours, ~17 questions, live terminal. No multiple choice. No theory. Every question is: here is a cluster, here is a task, complete it correctly before time runs out. The average candidate has 7 minutes per question.

This curriculum trains for that reality. Every sprint is framed as a cluster incident. Every task has a time limit. Every phase ends with timed repetition — because knowing the concept is not enough. You must execute it in under 5 minutes without hesitation.

**The mental model arc:**
- Phase 1: "What is this cluster and how do I talk to it?"
- Phase 2: "How do I run, configure, and expose workloads?"
- Phase 3: "How do I store data and control where things run?"
- Phase 4: "How do I build, upgrade, and back up the cluster itself?"
- Phase 5: "How do I diagnose and fix things when they break?"
- Phase 6: "Can I do all of this in 2 hours under exam pressure?"

**Sprint type legend:**
- 🔭 Conceptual — mental model, observation. No manifests written.
- 🔨 Build — writes YAML manifests under timed conditions
- 🔥 Gauntlet — pure break-fix and troubleshooting, no teaching

**Runmatic Act 2 sync:**
Where a sprint aligns with a Runmatic Act 2 sprint, it is noted. Do Runmatic first (mental model), then the CKA sprint (exam speed). Same concept, different modes, same day.

---

## CKA Exam Domain Coverage

| Domain | Weight | Primary Sprints |
|--------|--------|----------------|
| Cluster Architecture, Installation & Configuration | 25% | 01, 04, 07, 14, 15, 16, 17 |
| Workloads & Scheduling | 15% | 02, 03, 08, 09, 11, 12 |
| Services & Networking | 20% | 05, 13, 20 |
| Storage | 10% | 10 |
| Troubleshooting | 30% | 18, 19, 20 (+ every break-fix bonus) |

---

## PHASE 1 — FOUNDATION (Sprints 01–04)
**Theme:** Understanding the cluster and talking to it fluently
**Environment:** KinD on local Mac
**Exit condition:** Vela can create, inspect, and delete any basic K8s object in under 3 minutes without looking anything up

---

### Sprint 01 — K8s Architecture + KinD + kubectl Fundamentals 🔭
**Runmatic sync:** Runmatic Act 2 Sprint 13 (K8s Mental Model) — do that first
**Duration:** 35 min
**Done condition:** KinD cluster named `orion` running. `kubectl get nodes` shows Ready. Vela can describe every control plane component from memory.

**The analogy:**
Vela knows Autosys inside out: a master daemon that knows every job, every dependency, every schedule. Agents on each server that actually run the jobs and report back. The master never runs jobs — it only manages state.

Kubernetes is the same model at scale. The control plane is the master brain — API server receives all commands, etcd stores all desired state (think: Autosys's database), scheduler decides which node runs which pod, controllers are background workers that keep reality matching the database. The kubelet on each worker node is the agent — it receives instructions and runs containers.

One critical difference from Autosys: Kubernetes never says "I ran that job." It says "I want 3 copies of that pod running at all times" — and then keeps making reality match that desire, forever, even as nodes fail. This is the reconciliation loop. It never stops.

**What Vela does:**
1. `kind create cluster --name orion` — create the cluster
2. `kubectl get nodes` — observe the node, its role, its status
3. `kubectl get pods -A` — see all system pods including control plane components
4. `kubectl get namespaces` — observe the system namespaces
5. `kubectl cluster-info` — control plane endpoint
6. `kubectl describe node orion-control-plane` — read the node's full status: capacity, conditions, running pods
7. `kubectl get pods -n kube-system` — identify: etcd, api-server, scheduler, controller-manager, kube-proxy, CoreDNS
8. Draw the architecture: which component does what, how they connect

**Key concepts:**
- Control plane components: API server, etcd, scheduler, controller-manager
- Worker node components: kubelet, kube-proxy, container runtime
- The reconciliation loop: desired state (etcd) vs actual state (reality) — controllers bridge the gap
- Why you talk to the API server for everything — it is the single entry point
- Namespace isolation — kube-system vs default vs user namespaces
- kubectl config: contexts, clusters, users — how kubectl knows which cluster to talk to

**CHEATSHEET items this sprint:**
- `kind create/delete cluster --name`
- `kubectl get nodes`, `kubectl get pods -A`
- `kubectl describe node [name]`
- `kubectl cluster-info`
- `kubectl config get-contexts`, `kubectl config use-context`

**Break-fix bonus (if 16+/20):**
`kubectl get nodes` shows the node status as `NotReady`. The cluster was working 5 minutes ago. `kubectl get pods -A` shows several pods in `Pending`. What component has failed and how do you confirm it?

**Connection to Sprint 02:** "You understand the cluster's brain. Now let's run the first thing on it — a Pod."

---

### Sprint 02 — Pods: The Atomic Unit 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 14 (Pods & Deployments) — do that first
**Duration:** 35 min
**Done condition:** Vela can create, inspect, exec into, read logs from, and delete a Pod — all imperatively — in under 4 minutes total.

**The analogy:**
In Docker, you ran containers directly: `docker run nginx`. In Kubernetes, you never run containers directly. The smallest thing K8s manages is a Pod — a wrapper around one or more containers that share a network namespace and storage. Think of a Pod as a single ship cabin: the containers inside can talk to each other on localhost, share volumes, but are isolated from other cabins.

The critical thing: a Pod created directly (not through a Deployment) is mortal. If it crashes, it stays dead. No restart. No replacement. Running Pods directly is only for debugging and one-off tasks — never for production workloads. That's what Deployments are for (Sprint 03).

**The scenario:**
> Cluster: `orion` | Namespace: `default` | Time: 7 min
> A developer needs a test pod running nginx to validate network connectivity. Create it, verify it's running, check its logs, exec in and confirm the network stack, then clean it up.

**What Vela does:**
1. `kubectl run nginx-test --image=nginx --port=80` — create pod imperatively
2. `kubectl get pod nginx-test` — watch it reach Running
3. `kubectl describe pod nginx-test` — read: node, IP, image, events, conditions
4. `kubectl logs nginx-test` — read nginx startup logs
5. `kubectl exec -it nginx-test -- /bin/bash` — get a shell inside the pod
6. Inside: `curl localhost`, `hostname`, `cat /etc/resolv.conf` — observe DNS config
7. `kubectl get pod nginx-test -o yaml` — see the full Pod spec K8s generated
8. `kubectl delete pod nginx-test` — clean up
9. **Speed round:** Repeat steps 1–8 from memory. Beat 4 minutes.

**Key concepts:**
- Pod as atomic unit — shared network (localhost between containers), shared volumes
- Pod lifecycle: Pending → Running → Succeeded/Failed/CrashLoopBackOff
- `kubectl run` vs `kubectl apply` — imperative vs declarative
- `-o yaml` — generate YAML from imperative commands (critical exam technique)
- Pod IP — ephemeral, changes on every restart
- `kubectl exec` — exec into running pod (same as `docker exec`)
- Events section in `kubectl describe` — the first place to look when something's wrong

**CHEATSHEET items this sprint:**
- `kubectl run [name] --image=[image] --port=[port] --dry-run=client -o yaml`
- `kubectl describe pod [name]` — look at Events section first
- `kubectl logs [pod] -f --previous`
- `kubectl exec -it [pod] -- /bin/bash`
- `kubectl delete pod [name] --force --grace-period=0`

**Break-fix bonus (if 16+/20):**
> Cluster: `orion` | Time: 10 min
> `kubectl run debug-pod --image=ngnix` was run (note the typo). The pod shows `ErrImagePull` then `ImagePullBackOff`. The engineer insists the image is correct. What's wrong and how do you fix it without deleting and recreating?

**Connection to Sprint 03:** "A Pod dies, it stays dead. Next sprint: make it self-healing with a Deployment."

---

### Sprint 03 — Deployments: Desired State + Rolling Updates + Rollbacks 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 14 (Pods & Deployments) — do that first
**Duration:** 35 min
**Done condition:** Deployment running with 3 replicas. Image updated with zero downtime. Rollback to previous version. All imperatively.

**The analogy:**
Remember Autosys job definitions — you define "this job should always be running, restart it if it fails, run it on any available agent." A Deployment is that concept applied to containers. You tell Kubernetes: "I want 3 copies of the API pod running at all times." The Deployment controller watches constantly. Pod dies? New one created in seconds. Node fails? Pods rescheduled. Image updated? Rolling replace — one at a time — so the service never goes down.

The Deployment doesn't run pods directly. It creates a ReplicaSet, which creates the pods. The Deployment manages ReplicaSets — each image update creates a new ReplicaSet, and the old one is kept (scaled to 0) for rollbacks. This is why `kubectl rollout undo` works: it just scales the previous ReplicaSet back up.

**The scenario:**
> Cluster: `orion` | Namespace: `api` | Time: 10 min
> Create the api-server Deployment with 3 replicas. Update it to a new image version. Something in the new version broke — roll it back before users notice.

**What Vela does:**
1. `kubectl create namespace api`
2. `kubectl create deployment api-server --image=nginx:1.24 --replicas=3 -n api`
3. `kubectl get pods -n api -w` — watch all 3 start
4. `kubectl get rs -n api` — see the ReplicaSet the Deployment created
5. `kubectl set image deployment/api-server nginx=nginx:1.25 -n api`
6. `kubectl rollout status deployment/api-server -n api` — watch the rolling update
7. `kubectl rollout history deployment/api-server -n api` — see revisions
8. `kubectl set image deployment/api-server nginx=nginx:broken-tag -n api` — simulate bad deploy
9. `kubectl rollout undo deployment/api-server -n api` — rollback
10. `kubectl rollout status deployment/api-server -n api` — confirm recovery
11. **Speed round:** Delete deployment, recreate, update, rollback — beat 8 minutes.

**Key concepts:**
- Deployment → ReplicaSet → Pods (the ownership chain)
- Rolling update strategy: maxSurge and maxUnavailable
- Why rollback works: old ReplicaSet is preserved at scale 0
- `--record` flag (deprecated but still seen on some exam versions — know it exists)
- `kubectl rollout pause/resume` — for staged rollouts
- Labels and selectors — how the Deployment knows which pods it owns

**CHEATSHEET items this sprint:**
- `kubectl create deployment [name] --image=[img] --replicas=[n]`
- `kubectl set image deployment/[name] [container]=[new-image]`
- `kubectl rollout status/history/undo deployment/[name]`
- `kubectl scale deployment [name] --replicas=[n]`

**Break-fix bonus (if 16+/20):**
> Cluster: `orion` | Namespace: `api` | Time: 10 min
> The api-server Deployment shows 3 desired, 3 current, but only 1 ready. Two pods are stuck in `Pending`. No error in the pod logs. What's wrong? (Hint: it's a scheduling issue — but what kind?)

**Connection to Sprint 04:** "Your Deployment is running. But you've been managing one cluster with one namespace. The exam gives you 6 different clusters. Next sprint: context switching and namespace fluency."

---

### Sprint 04 — Namespaces + Context Switching + Exam Shell Setup 🔭
**Duration:** 35 min
**Done condition:** Exam shell aliases configured. Vela can switch between 3 simulated cluster contexts in under 10 seconds each. All aliases work.

**The analogy:**
In Splunk, you have multiple indexes — prod, dev, staging. You query the right index explicitly or you get wrong data. In Kubernetes, namespaces are those indexes. Same cluster, logically isolated environments. A pod in namespace `payments` cannot accidentally see pods in namespace `auth` unless you explicitly create networking rules.

The CKA exam gives you 6 cluster contexts. Each question tells you which cluster to use. Forgetting to switch context before answering a question means your work lands in the wrong cluster — and you get zero credit for that question. Context switching is not a nice-to-have skill. It is a critical exam survival skill.

**The scenario:**
> You've just started your CKA exam. You have 6 cluster contexts. Configure your environment and practice switching between them before your first question.

**What Vela does:**
1. Configure exam aliases — run these and add to `~/.bashrc`:
   ```bash
   alias k=kubectl
   export do="--dry-run=client -o yaml"
   export now="--force --grace-period=0"
   source <(kubectl completion bash)
   complete -o default -F __start_kubectl k
   ```
2. `kubectl config get-contexts` — list all contexts
3. `kubectl config current-context` — see active context
4. `kubectl config use-context [name]` — switch context
5. Create 2 additional KinD clusters: `kind create cluster --name alpha`, `kind create cluster --name beta`
6. Practice: switch to `orion`, create a pod. Switch to `alpha`, verify pod isn't there.
7. `kubectl config set-context --current --namespace=kube-system` — set default namespace for a context
8. Practice the full exam flow: read question → identify cluster → switch context → execute → verify
9. **Speed drill:** Switch contexts 10 times, 3-second target each.

**Key concepts:**
- Namespaces: logical isolation within a cluster
- `kubectl -n [namespace]` vs `kubectl --all-namespaces` vs `-A`
- kubeconfig: clusters + users + contexts (a context binds one cluster to one user)
- `kubectl config` subcommands: get-contexts, use-context, set-context, current-context
- Why forgetting to set context is the #1 silent failure on the CKA exam
- Namespace-scoped vs cluster-scoped resources (pods = namespace-scoped; nodes = cluster-scoped)

**CHEATSHEET items this sprint:**
- `kubectl config use-context [name]`
- `kubectl config get-contexts`
- `kubectl config set-context --current --namespace=[ns]`
- Full alias block for exam setup
- `kubectl get all -n [namespace]`
- `kubectl get [resource] --all-namespaces -o wide`

**EXAM_SETUP.md:** Claude writes this file now. Vela reads it at the start of every mock exam and on exam day.

**Break-fix bonus (if 16+/20):**
> You ran `kubectl get pods` and see nothing. The question said the pod was created in namespace `monitoring` on cluster `orion`. What are the two things you check first?

**Connection to Sprint 05:** "Namespaces and contexts locked in. Now: how do pods find each other across namespaces? Services and DNS."

---

## PHASE 2 — CORE WORKLOADS (Sprints 05–09)
**Theme:** Running, configuring, and exposing real workloads
**Exit condition:** All core workload types created and debugged imperatively under time pressure

---

### Sprint 05 — Services + CoreDNS + DNS Debugging 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 15 (Services & DNS) — do that first
**Duration:** 35 min
**Done condition:** ClusterIP and NodePort services created. DNS resolution verified from inside a pod. API pod reachable by DNS name.

**The analogy:**
Pods are ephemeral — they get replaced with new IP addresses constantly. Connecting pods directly by IP is like calling your PostgreSQL server by its current DHCP address. It works until it doesn't.

A Service is a stable virtual IP and DNS name in front of a group of pods. When the API pod calls `http://database-svc:5432`, CoreDNS resolves `database-svc` to the Service's ClusterIP, which load-balances to whichever database pods are currently running. The pods come and go. The Service name and IP are permanent.

Vela knows DNS from app support. Same concept — names instead of IPs, a resolver in the middle. The K8s DNS name format is: `[service].[namespace].svc.cluster.local`. That's the full address. Within the same namespace, just `[service]` works.

**The scenario:**
> Cluster: `orion` | Namespace: `api` | Time: 8 min
> The frontend team says they can't reach the api-server deployment. Both pods are running. They're trying to connect by IP. Fix this properly.

**What Vela does:**
1. `kubectl expose deployment api-server --port=80 --target-port=80 -n api` — create ClusterIP service
2. `kubectl get svc api-server -n api` — observe ClusterIP, port, selector
3. `kubectl describe svc api-server -n api` — see the Endpoints (pod IPs the service routes to)
4. Run a debug pod: `kubectl run curl-test --image=curlimages/curl -it --rm -- sh`
5. Inside: `curl http://api-server.api.svc.cluster.local` — DNS resolution working
6. Inside: `nslookup api-server.api.svc.cluster.local` — see CoreDNS response
7. `kubectl expose deployment api-server --port=80 --type=NodePort --name=api-nodeport -n api`
8. `kubectl get svc api-nodeport -n api` — see the high NodePort number
9. `curl localhost:[nodeport]` from host machine — reach the pod from outside the cluster

**Key concepts:**
- ClusterIP (internal only) vs NodePort (external via node IP) vs LoadBalancer (cloud only)
- Service selector — how the Service knows which pods it routes to (must match pod labels)
- Endpoints object — the actual pod IPs behind a Service (check this when Service isn't routing)
- CoreDNS — the in-cluster DNS server. Full FQDN: `[svc].[ns].svc.cluster.local`
- Headless services (`clusterIP: None`) — direct pod DNS, used for StatefulSets
- A Service with no matching endpoints = selector mismatch (most common Service bug)

**CHEATSHEET items this sprint:**
- `kubectl expose deployment [name] --port=[p] --target-port=[p] --type=[ClusterIP|NodePort]`
- `kubectl get endpoints [svc-name]` — verify pods are behind the service
- DNS format: `[svc].[namespace].svc.cluster.local`
- Debug DNS: `kubectl run tmp --image=busybox:1.28 --rm -it -- nslookup [svc].[ns]`

**Break-fix bonus (if 16+/20):**
> Cluster: `orion` | Namespace: `api`
> `kubectl get svc api-server` shows ClusterIP is assigned. But `kubectl get endpoints api-server` shows `<none>`. The pods are running. What's wrong?

**Connection to Sprint 06:** "Service finds the pods. But the pods are reading the wrong database URL — it's hardcoded in the image. Next sprint: ConfigMaps and Secrets."

---

### Sprint 06 — ConfigMaps + Secrets: All 4 Consumption Patterns 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 16 (ConfigMaps & Secrets) — do that first
**Duration:** 35 min
**Done condition:** ConfigMap and Secret created imperatively. Consumed in a pod via env var (single key), envFrom (all keys), volume mount, and command-line flag — all four patterns working.

**The analogy:**
In Docker, config came from `.env` files or `-e` flags. In K8s, config is promoted to first-class cluster objects. ConfigMaps are for non-sensitive config: database hostnames, log levels, feature flags. Secrets are for sensitive data: passwords, API keys, TLS certs.

Critical exam knowledge: K8s Secrets are base64-encoded, NOT encrypted. Anyone with kubectl access to the namespace can `kubectl get secret -o yaml` and base64-decode the value. This is widely misunderstood by candidates. In production, use Vault or AWS Secrets Manager. On the exam, just know how to use them.

**The scenario:**
> Cluster: `orion` | Namespace: `config-lab` | Time: 10 min
> The api-server needs its database URL and log level from a ConfigMap, and its database password from a Secret. Configure all of this without touching the image.

**What Vela does:**
1. `kubectl create namespace config-lab`
2. `kubectl create configmap api-config --from-literal=LOG_LEVEL=INFO --from-literal=DB_HOST=postgres -n config-lab`
3. `kubectl create secret generic api-secret --from-literal=DB_PASSWORD=supersecret -n config-lab`
4. Write a pod YAML (4 variants — one at a time):

   **Pattern 1 — Single env var from ConfigMap:**
   ```yaml
   env:
   - name: LOG_LEVEL
     valueFrom:
       configMapKeyRef:
         name: api-config
         key: LOG_LEVEL
   ```

   **Pattern 2 — All keys from ConfigMap as env vars:**
   ```yaml
   envFrom:
   - configMapRef:
       name: api-config
   ```

   **Pattern 3 — Secret as env var:**
   ```yaml
   env:
   - name: DB_PASSWORD
     valueFrom:
       secretKeyRef:
         name: api-secret
         key: DB_PASSWORD
   ```

   **Pattern 4 — ConfigMap as volume mount (file-based config):**
   ```yaml
   volumes:
   - name: config-vol
     configMap:
       name: api-config
   containers:
   - volumeMounts:
     - name: config-vol
       mountPath: /etc/config
   ```

5. For each: `kubectl exec -it [pod] -- env | grep [key]` to verify
6. For pattern 4: `kubectl exec -it [pod] -- cat /etc/config/LOG_LEVEL`

**Key concepts:**
- ConfigMap for non-sensitive, Secret for sensitive — the split is semantic AND operational
- Four consumption patterns: single env var, all-keys envFrom, volume mount, projected volume
- `kubectl create configmap --from-file` vs `--from-literal` vs `--from-env-file`
- Base64 encoding (not encryption) for Secrets — `echo -n 'value' | base64`
- Updating a ConfigMap doesn't restart pods — volume mounts update eventually, env vars never update
- `kubectl get secret [name] -o jsonpath='{.data.key}' | base64 -d` — read a secret value

**CHEATSHEET items this sprint:**
- `kubectl create configmap [name] --from-literal=KEY=VALUE`
- `kubectl create secret generic [name] --from-literal=KEY=VALUE`
- All 4 consumption pattern YAML snippets
- `kubectl get secret [name] -o jsonpath='{.data.[key]}' | base64 -d`

**Break-fix bonus (if 16+/20):**
> A pod using `envFrom: configMapRef: name: app-config` is failing with `CreateContainerConfigError`. The ConfigMap `app-config` exists. What's the most likely cause?

**Connection to Sprint 07:** "Config and secrets are separate objects. Now: who is allowed to DO things in this cluster? RBAC."

---

### Sprint 07 — RBAC: Roles, ClusterRoles, Bindings, ServiceAccounts 🔨
**Duration:** 35 min
**Done condition:** ServiceAccount created. Role scoped to one namespace created. RoleBinding linking them created. `kubectl auth can-i` confirms exact permissions. ClusterRole for read-only access created and bound.

**The analogy:**
Vela's used Splunk's role-based access control: admin, power user, user — each with different search and dashboard permissions scoped to certain indexes. Kubernetes RBAC is the same model: Roles define what actions are allowed on what resources. Bindings attach those Roles to users, groups, or ServiceAccounts.

The critical distinction: Role + RoleBinding = namespace-scoped. ClusterRole + ClusterRoleBinding = cluster-wide. A pod that needs to call the K8s API (like a CI/CD agent) uses a ServiceAccount. The ServiceAccount is bound to a Role that allows exactly what it needs — no more.

**The scenario:**
> Cluster: `orion` | Namespace: `ci` | Time: 10 min
> The CI/CD pipeline runs as a pod in the `ci` namespace. It needs to list and get pods in the `ci` namespace but nothing else. Create the ServiceAccount, Role, and RoleBinding. Verify with `kubectl auth can-i`.

**What Vela does:**
1. `kubectl create namespace ci`
2. `kubectl create serviceaccount ci-runner -n ci`
3. `kubectl create role pod-reader --verb=get,list --resource=pods -n ci`
4. `kubectl create rolebinding ci-runner-binding --role=pod-reader --serviceaccount=ci:ci-runner -n ci`
5. `kubectl auth can-i list pods --as=system:serviceaccount:ci:ci-runner -n ci` → yes
6. `kubectl auth can-i delete pods --as=system:serviceaccount:ci:ci-runner -n ci` → no
7. `kubectl auth can-i list pods --as=system:serviceaccount:ci:ci-runner -n default` → no (namespace scoped)
8. `kubectl create clusterrole global-pod-reader --verb=get,list,watch --resource=pods`
9. `kubectl create clusterrolebinding global-reader-binding --clusterrole=global-pod-reader --serviceaccount=ci:ci-runner`
10. `kubectl auth can-i list pods --as=system:serviceaccount:ci:ci-runner -n default` → now yes

**Key concepts:**
- Role vs ClusterRole: namespace-scoped vs cluster-wide
- RoleBinding vs ClusterRoleBinding: attaches to namespace vs cluster
- You CAN bind a ClusterRole with a RoleBinding — gives cluster-wide permissions only in one namespace
- ServiceAccounts vs Users: SAs are for pods/processes; Users are for humans (K8s doesn't manage users)
- `kubectl auth can-i` — the essential RBAC testing command
- Default ServiceAccount: every pod gets `default` SA in its namespace if none specified
- SA token is mounted at `/var/run/secrets/kubernetes.io/serviceaccount/`

**CHEATSHEET items this sprint:**
- `kubectl create serviceaccount [name] -n [ns]`
- `kubectl create role [name] --verb=[v1,v2] --resource=[r] -n [ns]`
- `kubectl create rolebinding [name] --role=[role] --serviceaccount=[ns:sa] -n [ns]`
- `kubectl create clusterrole [name] --verb=[v] --resource=[r]`
- `kubectl auth can-i [verb] [resource] --as=[user/sa] -n [ns]`

**Break-fix bonus (if 16+/20):**
> A pod is getting `403 Forbidden` when calling the K8s API to list ConfigMaps. The pod uses ServiceAccount `app-reader`. The Role `cm-reader` exists with `get,list` on configmaps. The RoleBinding `app-reader-binding` exists. Still 403. Why?

**Connection to Sprint 08:** "Deployments run forever. But some tasks should run once and stop. Others should run on every node. Next sprint: DaemonSets, Jobs, CronJobs, Static Pods."

---

### Sprint 08 — Workload Variants: DaemonSets, Jobs, CronJobs, Static Pods 🔨
**Duration:** 35 min
**Done condition:** One of each type created and working. Static pod running without the API server's involvement (verified by location).

**The analogy:**
Autosys has different job types: regular jobs (run when triggered), daemon jobs (always running), scheduled jobs (run on a cron). Kubernetes has the same:
- DaemonSet = a process that must run on every node. Log collectors, monitoring agents, network plugins. If a new node joins the cluster, the DaemonSet pod is automatically placed on it.
- Job = run this task once to completion. Database migration, backup script, batch processing. When done, it's done.
- CronJob = a Job run on a schedule. The cron wrapper around a Job.
- Static Pod = a pod defined by a file in `/etc/kubernetes/manifests/` on the node. The kubelet runs it directly — no API server needed. This is how the control plane itself runs.

**The scenario:**
> Cluster: `orion` | Time: 12 min
> 1. Deploy a log collector as a DaemonSet — must run on every node
> 2. Run a one-time database migration as a Job
> 3. Schedule a weekly backup as a CronJob
> 4. Create a static pod on the control plane node

**What Vela does:**
1. Write DaemonSet YAML (no imperative shortcut — use `--dry-run=client -o yaml` from a Deployment as base)
2. `kubectl get ds -n kube-system` — observe kube-proxy as a real DaemonSet example
3. `kubectl create job db-migration --image=busybox -- /bin/sh -c "echo migration complete"`
4. `kubectl get job db-migration -w` — watch it complete
5. `kubectl logs job/db-migration`
6. `kubectl create cronjob weekly-backup --image=busybox --schedule="0 0 * * 0" -- /bin/sh -c "echo backup"`
7. `kubectl get cronjob weekly-backup`
8. For static pod: `kubectl get node -o wide` → get node name → `docker exec` into the KinD node
9. Write a pod YAML to `/etc/kubernetes/manifests/static-nginx.yaml` inside the node
10. `kubectl get pod static-nginx-[node-name]` — appears without kubectl apply (kubelet picked it up)

**Key concepts:**
- DaemonSet: one pod per node, automatically follows node additions
- Job: `completions`, `parallelism`, `backoffLimit` — what happens on failure
- CronJob: cron syntax, `concurrencyPolicy` (Allow/Forbid/Replace), `successfulJobsHistoryLimit`
- Static pod: lives in `/etc/kubernetes/manifests/`, kubelet-managed, name = `[pod-name]-[node-name]`
- How the control plane itself runs: api-server, etcd, scheduler, controller-manager are all static pods

**CHEATSHEET items this sprint:**
- DaemonSet YAML skeleton (kind: DaemonSet, no replicas field)
- `kubectl create job [name] --image=[img] -- [cmd]`
- `kubectl create cronjob [name] --image=[img] --schedule="[cron]" -- [cmd]`
- Static pod path: `/etc/kubernetes/manifests/`
- `kubectl get pods --field-selector=spec.nodeName=[node]`

**Connection to Sprint 09:** "One container per pod. But what if two containers need to share a filesystem? Sidecar and init container patterns."

---

### Sprint 09 — Multi-Container Pods: Sidecar + Init Containers 🔨
**Duration:** 35 min
**Done condition:** Pod with sidecar container sharing a volume with the main container. Pod with init container that runs to completion before the main container starts.

**The analogy:**
Think of a pod as a truck cab — the main container is the driver, but sometimes you need a co-pilot. The sidecar pattern puts a helper process in the same pod that shares the same storage and network. Classic use: a log-shipping sidecar reads logs from a shared volume and forwards them to Splunk (Vela knows this pattern — she's been on the receiving end of those logs for 13 years).

Init containers run before the main container starts. They're the equivalent of "wait for the database to be ready" checks that Vela has written in shell scripts as part of job startup sequences in Autosys. Except K8s enforces them natively — the main container doesn't start until every init container exits with 0.

**The scenario:**
> Cluster: `orion` | Namespace: `default` | Time: 10 min
> Create a pod where: (1) an init container writes a config file to a shared volume, and (2) the main container reads that file on startup.

**What Vela does:**
1. Write multi-container pod with init container:
   ```yaml
   initContainers:
   - name: config-writer
     image: busybox
     command: ['sh', '-c', 'echo "app_mode=production" > /config/app.conf']
     volumeMounts:
     - name: config-vol
       mountPath: /config
   containers:
   - name: app
     image: busybox
     command: ['sh', '-c', 'cat /config/app.conf && sleep 3600']
     volumeMounts:
     - name: config-vol
       mountPath: /config
   volumes:
   - name: config-vol
     emptyDir: {}
   ```
2. `kubectl apply -f multi-pod.yaml`
3. `kubectl get pod [name]` — watch Init:0/1 → Init:1/1 → Running
4. `kubectl logs [pod] -c config-writer` — init container logs
5. `kubectl logs [pod] -c app` — main container output
6. Add a sidecar that tails the same file: write updated YAML with two containers sharing the volume
7. Verify both containers can read/write the shared volume simultaneously

**Key concepts:**
- emptyDir volume: shared between containers in the same pod, deleted when pod is deleted
- Init containers run sequentially, main containers run in parallel
- `kubectl logs [pod] -c [container-name]` — specify container when pod has multiple
- `kubectl describe pod` shows init container status separately
- Common exam use case: init container waits for a service (`nslookup [service]`) before main starts
- Ambassador pattern (proxy sidecar) and adapter pattern — know they exist, exam rarely tests YAML

**CHEATSHEET items this sprint:**
- Multi-container pod YAML structure (initContainers + containers + shared volume)
- `kubectl logs [pod] -c [container]`
- `kubectl exec -it [pod] -c [container] -- sh`
- emptyDir volume YAML

**Connection to Sprint 10:** "Containers sharing data within one pod. But what about data that survives the pod's death? Storage."

---

## PHASE 3 — STORAGE + SCHEDULING (Sprints 10–13)
**Theme:** Persistent data and controlled placement
**Exit condition:** PVCs, node affinity, resource quotas, and NetworkPolicies working correctly

---

### Sprint 10 — Storage: PV, PVC, StorageClass 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 17 (PVs & PVCs) — do that first
**Duration:** 35 min
**Done condition:** PersistentVolume created. PVC bound to it. Pod writing data to the PVC. Pod deleted and replaced — data survives.

**The analogy:**
In Docker, named volumes were simple: Docker managed a directory on the host. In Kubernetes, pods can run on any node in the cluster — the storage must survive pod death AND be accessible regardless of where the pod reschedules.

A PersistentVolume is a piece of storage the cluster admin has provisioned — like a network-attached disk. A PersistentVolumeClaim is a pod's request: "I need 1Gi of ReadWriteOnce storage." The cluster matches the claim to a volume. The pod doesn't care where the storage physically lives — it just mounts it.

StorageClass automates this: instead of pre-provisioning PVs manually, the StorageClass provisions them on-demand when a PVC is created. KinD ships with a built-in StorageClass backed by local storage.

**The scenario:**
> Cluster: `orion` | Namespace: `database` | Time: 10 min
> The database pod was rescheduled and lost all its data because it had no persistent storage. Fix this permanently.

**What Vela does:**
1. `kubectl get storageclass` — see KinD's default StorageClass
2. Write a PVC manifest:
   ```yaml
   apiVersion: v1
   kind: PersistentVolumeClaim
   metadata:
     name: db-data
     namespace: database
   spec:
     accessModes: [ReadWriteOnce]
     resources:
       requests:
         storage: 1Gi
   ```
3. `kubectl apply -f pvc.yaml`
4. `kubectl get pvc -n database` — watch status: Pending → Bound
5. Write a pod that mounts the PVC, writes data to it
6. `kubectl exec` into pod, write a file
7. `kubectl delete pod` — pod is gone
8. Create new pod with same PVC — verify data is still there
9. `kubectl describe pvc db-data` — understand the Bound PV, capacity, access mode
10. `kubectl get pv` — see the underlying PersistentVolume

**Key concepts:**
- PV (admin-provisioned or dynamically created) vs PVC (pod's request)
- Access modes: ReadWriteOnce (one node), ReadOnlyMany (multiple nodes read), ReadWriteMany (multiple nodes read/write)
- Reclaim policies: Retain (PV survives PVC deletion), Delete (PV deleted with PVC), Recycle (deprecated)
- StorageClass: defines the provisioner — KinD uses `rancher.io/local-path`
- Binding: PVC binds to first PV that satisfies its requirements
- StatefulSets use volumeClaimTemplates — each pod gets its own PVC automatically

**CHEATSHEET items this sprint:**
- PVC YAML skeleton
- `kubectl get pv,pvc -A`
- Access modes shorthand: RWO, ROX, RWX
- `kubectl describe pvc [name]` — check Bound PV and access mode
- StatefulSet volumeClaimTemplates pattern

**Break-fix bonus (if 16+/20):**
> PVC status shows `Pending` for 5 minutes. No PV was pre-created. StorageClass exists. Pod using this PVC shows `ContainerCreating`. What's wrong and what's the fix?

**Connection to Sprint 11:** "Data is persistent. But pods are landing on the wrong nodes. Next sprint: taints, tolerations, and affinity."

---

### Sprint 11 — Scheduling: Taints, Tolerations, Node Affinity 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 19 (HPA) — partial overlap on resource requests
**Duration:** 35 min
**Done condition:** Node tainted. Pod without toleration stays Pending. Pod with toleration schedules on tainted node. Node affinity rule enforced.

**The analogy:**
In Autosys, you can configure jobs to run only on specific agent machines — "this job needs the machine with the Oracle client installed." Taints and tolerations are the Kubernetes equivalent. A taint on a node says: "Don't schedule pods here unless they explicitly tolerate this." A pod with a toleration says: "I can handle that taint — you can place me there."

Node affinity is the positive version: "I prefer (or require) to run on nodes with this label." Used for: GPU nodes, high-memory nodes, specific availability zones, dedicated hardware.

**The scenario:**
> Cluster: `orion` | Time: 10 min
> The cluster has a GPU node that must only run GPU workloads. Taint the node. Verify regular pods can't schedule there. Deploy a GPU workload pod that tolerates the taint.

**What Vela does:**
1. `kubectl get nodes` — identify nodes
2. `kubectl taint node orion-worker dedicated=gpu:NoSchedule`
3. `kubectl run regular-pod --image=nginx` — observe: Pending (no toleration)
4. `kubectl describe pod regular-pod` — see "0/1 nodes are available: 1 node(s) had untolerated taint"
5. Write pod YAML with toleration:
   ```yaml
   tolerations:
   - key: "dedicated"
     operator: "Equal"
     value: "gpu"
     effect: "NoSchedule"
   ```
6. Apply — pod schedules on the tainted node
7. `kubectl label node orion-worker zone=us-east-1a`
8. Write pod with nodeAffinity:
   ```yaml
   affinity:
     nodeAffinity:
       requiredDuringSchedulingIgnoredDuringExecution:
         nodeSelectorTerms:
         - matchExpressions:
           - key: zone
             operator: In
             values: [us-east-1a]
   ```
9. Verify pod lands on the labeled node
10. `kubectl taint node orion-worker dedicated=gpu:NoSchedule-` — remove the taint (note the `-`)

**Key concepts:**
- Taint effects: NoSchedule (hard block), PreferNoSchedule (soft), NoExecute (evicts existing pods)
- Toleration operators: Equal (matches value), Exists (matches key regardless of value)
- nodeSelector (simple label match) vs nodeAffinity (complex expressions)
- required vs preferred affinity — required is hard, preferred has a weight
- Removing a taint: `kubectl taint node [name] [key]-` (the dash removes it)
- `kubectl cordon` / `kubectl uncordon` — soft version: new pods won't schedule, existing pods stay

**CHEATSHEET items this sprint:**
- `kubectl taint node [name] key=value:Effect`
- `kubectl taint node [name] key=value:Effect-` (remove)
- Toleration YAML snippet
- nodeAffinity YAML skeleton (required vs preferred)
- `kubectl label node [name] key=value`

**Connection to Sprint 12:** "Pods are scheduling on the right nodes. But one team is consuming all cluster resources. Resource management."

---

### Sprint 12 — Resource Management: Requests, Limits, ResourceQuotas 🔨
**Duration:** 35 min
**Done condition:** Pod with requests and limits set. ResourceQuota enforced in a namespace — pod that exceeds quota is rejected. LimitRange sets defaults.

**The analogy:**
Shared database servers at Vela's company have connection limits. If one application grabs all connections, everything else fails. Resource requests and limits are K8s's answer to this: requests tell the scheduler "I need at least this much CPU/memory to run" — it won't place me where there isn't room. Limits say "I'm not allowed to use more than this" — the kernel will throttle or kill me if I exceed it.

ResourceQuota is the namespace-level version: "This team's namespace cannot collectively consume more than X CPU and Y memory." DevOps team sets the quota. The applications must fit within it.

**The scenario:**
> Cluster: `orion` | Namespace: `team-a` | Time: 10 min
> Set resource limits on the API pod. Create a ResourceQuota that prevents team-a from consuming more than 2 CPU and 2Gi memory. Verify a pod that would exceed the quota is rejected.

**What Vela does:**
1. `kubectl create namespace team-a`
2. Write ResourceQuota:
   ```yaml
   apiVersion: v1
   kind: ResourceQuota
   metadata:
     name: team-a-quota
     namespace: team-a
   spec:
     hard:
       requests.cpu: "2"
       requests.memory: 2Gi
       limits.cpu: "4"
       limits.memory: 4Gi
       pods: "10"
   ```
3. Try to create a pod WITHOUT requests/limits in the quota-enforced namespace — observe error
4. Create pod WITH requests/limits — succeeds
5. Try to create a pod that would exceed the quota — observe rejection
6. `kubectl describe quota team-a-quota -n team-a` — see used vs hard limits
7. Write LimitRange that sets defaults:
   ```yaml
   kind: LimitRange
   spec:
     limits:
     - type: Container
       default:
         cpu: 200m
         memory: 256Mi
       defaultRequest:
         cpu: 100m
         memory: 128Mi
   ```
8. Verify a pod without explicit resources gets the LimitRange defaults

**Key concepts:**
- Requests (scheduling guarantee) vs Limits (runtime enforcement)
- CPU measured in millicores (500m = 0.5 CPU), memory in Mi/Gi
- QoS classes: Guaranteed (req=limit), Burstable (req<limit), BestEffort (no req/limit) — determines eviction order
- ResourceQuota enforces limits at namespace level — requires pods to have requests set
- LimitRange provides defaults — removes the "forgot to set resources" footgun
- HPA (Runmatic Sprint 19) requires requests to be set — no requests = HPA can't calculate percentage

**CHEATSHEET items this sprint:**
- Resource requests/limits YAML snippet
- ResourceQuota YAML skeleton
- LimitRange default YAML
- `kubectl describe quota -n [ns]`
- CPU units: 1 = 1000m; Memory: 1Gi = 1024Mi

**Connection to Sprint 13:** "Pods scheduled correctly, resources controlled. Now: what traffic can reach these pods? Ingress and NetworkPolicies."

---

### Sprint 13 — Networking: Ingress + NetworkPolicies 🔨
**Runmatic sync:** Runmatic Act 2 Sprint 18 (Ingress) — do that first
**Duration:** 35 min
**Done condition:** Ingress routing traffic to two services based on path. NetworkPolicy isolating a namespace so only specific pods can communicate.

**The analogy:**
Ingress is the Nginx reverse proxy from Runmatic Sprint 09 — but elevated to the cluster level. One entry point, routing to different services based on hostname or path. The Ingress controller (Nginx, Traefik) is the actual proxy process. The Ingress resource is the routing rules you write.

NetworkPolicy is a firewall rule for pod-to-pod traffic. By default, all pods can reach all other pods in a Kubernetes cluster — a misconfigured app can accidentally connect to the production database. NetworkPolicy changes this: "Only pods labeled `app=api` in namespace `payments` can reach the database on port 5432. All other traffic: denied."

**The scenario:**
> Cluster: `orion` | Time: 12 min
> Route `/api` traffic to the api-server service and `/` to the frontend service via an Ingress.
> Then: isolate the `database` namespace — only pods labeled `role=api` may connect on port 5432.

**What Vela does:**
1. Deploy Nginx ingress controller (KinD config): `kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml`
2. Write Ingress resource:
   ```yaml
   apiVersion: networking.k8s.io/v1
   kind: Ingress
   metadata:
     name: runmatic-ingress
   spec:
     ingressClassName: nginx
     rules:
     - host: orion.local
       http:
         paths:
         - path: /api
           pathType: Prefix
           backend:
             service:
               name: api-server
               port:
                 number: 80
         - path: /
           pathType: Prefix
           backend:
             service:
               name: frontend
               port:
                 number: 80
   ```
3. Test routing via curl with Host header
4. Write NetworkPolicy for database isolation:
   ```yaml
   apiVersion: networking.k8s.io/v1
   kind: NetworkPolicy
   metadata:
     name: db-isolation
     namespace: database
   spec:
     podSelector: {}
     policyTypes: [Ingress]
     ingress:
     - from:
       - podSelector:
           matchLabels:
             role: api
       ports:
       - port: 5432
   ```
5. Test: pod without `role=api` label cannot reach database port
6. Test: pod with `role=api` label can reach it

**Key concepts:**
- Ingress controller (the running proxy) vs Ingress resource (the routing rules) — these are separate
- `ingressClassName` must match the deployed controller
- NetworkPolicy is additive — multiple policies OR together
- Empty podSelector `{}` means "all pods in this namespace"
- Default-deny pattern: create a policy that selects all pods and allows nothing
- namespaceSelector in NetworkPolicy — allow traffic from specific namespaces
- NetworkPolicy requires a CNI that supports it (Calico, Cilium — not Flannel)

**CHEATSHEET items this sprint:**
- Ingress YAML skeleton (host + path routing)
- NetworkPolicy YAML for ingress restriction
- Default-deny NetworkPolicy pattern
- `kubectl get ingress -A`
- `kubectl describe networkpolicy [name] -n [ns]`

---

## PHASE 4 — CLUSTER OPERATIONS (Sprints 14–17)
**Theme:** Building, upgrading, securing, and backing up the cluster itself
**Environment:** Requires VMs. Use Multipass (free, local) or KillerCoda (browser-based) for Sprints 14 and 16. KinD continues for Sprints 15 and 17.
**Exit condition:** Vela can install, upgrade, back up, restore, and secure a Kubernetes cluster

---

### Sprint 14 — kubeadm: Install a Cluster from Scratch 🔨
**Environment:** Multipass VMs or KillerCoda — NOT KinD
**Duration:** 35 min
**Done condition:** Two-node cluster running (`kubectl get nodes` shows 1 control plane + 1 worker, both Ready). A pod scheduled on the worker node.

**The analogy:**
KinD is Docker Desktop for K8s — it hides everything. kubeadm is how real clusters are built on bare metal and VMs. The process mirrors setting up a production database server: install the software, initialize the master, configure it, then join the workers. You've done the manual server setup equivalent hundreds of times in your career — this is that process made reproducible.

**The scenario:**
> Cluster: `nebula` | Time: 20 min
> You've been handed two fresh Ubuntu VMs. Build a K8s cluster. Control plane on VM1, worker on VM2.

**What Vela does:**
On both VMs (prerequisite steps):
1. Disable swap: `swapoff -a`
2. Load kernel modules: `modprobe overlay`, `modprobe br_netfilter`
3. Set sysctl params for networking
4. Install containerd
5. Install kubeadm, kubelet, kubectl

On control plane (VM1):
6. `kubeadm init --pod-network-cidr=10.244.0.0/16`
7. Copy kubeconfig: `mkdir -p $HOME/.kube && cp /etc/kubernetes/admin.conf $HOME/.kube/config`
8. Install CNI: `kubectl apply -f [flannel or calico manifest]`
9. `kubectl get nodes` — control plane Ready

On worker (VM2):
10. `kubeadm join [control-plane-IP]:6443 --token [token] --discovery-token-ca-cert-hash sha256:[hash]`

On control plane:
11. `kubectl get nodes` — both nodes Ready
12. `kubectl run test-pod --image=nginx` — verify it schedules on worker

**Key concepts:**
- kubeadm init: bootstraps the control plane, creates cluster CA, generates kubeconfig
- `--pod-network-cidr`: must match the CNI plugin you'll install
- The join token: valid for 24 hours — `kubeadm token create --print-join-command` to regenerate
- CNI plugin: required before nodes become Ready (without CNI, nodes stay NotReady)
- `kubeadm reset`: start over on a node — useful when something goes wrong
- `/etc/kubernetes/` directory structure: manifests, pki certs, admin.conf

**CHEATSHEET items this sprint:**
- kubeadm init full sequence
- Post-init kubeconfig setup commands
- `kubeadm token create --print-join-command`
- `kubeadm reset` — when to use
- CNI install step (flannel URL or calico URL)

**Connection to Sprint 15:** "Cluster built. What happens if etcd gets corrupted? Backup and restore."

---

### Sprint 15 — etcd: Backup and Restore 🔨
**Duration:** 35 min
**Done condition:** etcd snapshot saved with correct flags. Snapshot verified. Full restore procedure completed. Cluster functional after restore.

**The analogy:**
Vela knows PostgreSQL backup and restore deeply. `pg_dump` → backup file. `pg_restore` → restore. etcd is exactly this pattern for Kubernetes. etcd is the cluster's database — it stores every resource definition, every secret, every node registration. Without etcd, the cluster has no memory. This sprint is `pg_dump`/`pg_restore` translated to K8s.

The exam almost always includes an etcd backup or restore question. The command is long, the flags are specific, and one wrong path means failure. This must be memorized cold.

**The scenario:**
> Cluster: `nebula` | Time: 10 min
> The cluster etcd is showing signs of corruption. Save a snapshot before it gets worse, then practice the full restore procedure.

**What Vela does:**
1. Locate etcd certs: `ls /etc/kubernetes/pki/etcd/`
2. Save snapshot:
   ```bash
   ETCDCTL_API=3 etcdctl snapshot save /opt/backup/etcd-snapshot.db \
     --endpoints=https://127.0.0.1:2379 \
     --cacert=/etc/kubernetes/pki/etcd/ca.crt \
     --cert=/etc/kubernetes/pki/etcd/server.crt \
     --key=/etc/kubernetes/pki/etcd/server.key
   ```
3. Verify: `ETCDCTL_API=3 etcdctl snapshot status /opt/backup/etcd-snapshot.db --write-out=table`
4. Simulate data loss: create a resource, then proceed to restore
5. Stop the API server static pod temporarily (move manifest out of `/etc/kubernetes/manifests/`)
6. Restore:
   ```bash
   ETCDCTL_API=3 etcdctl snapshot restore /opt/backup/etcd-snapshot.db \
     --data-dir=/var/lib/etcd-restore
   ```
7. Update etcd static pod manifest to point to new data dir
8. Move API server manifest back
9. `kubectl get pods` — cluster functional, data from before the "loss" is gone, backup state restored

**Key concepts:**
- etcd is THE database of a Kubernetes cluster — all cluster state lives here
- `ETCDCTL_API=3` — must be set (or the wrong API version is used)
- All four flags required: `--endpoints`, `--cacert`, `--cert`, `--key`
- Cert locations: always in `/etc/kubernetes/pki/etcd/` on kubeadm clusters
- Restore creates a new data directory — must update the etcd manifest to use it
- Snapshot verify: always verify after saving — a corrupt backup is useless

**CHEATSHEET items this sprint:**
- Full etcdctl snapshot save command with all flags
- Full etcdctl snapshot restore command
- `snapshot status` verify command
- etcd cert paths on kubeadm cluster
- etcd data dir: `/var/lib/etcd` (default), update manifest `--data-dir` after restore

**Break-fix bonus (if 16+/20):**
> After restore, `kubectl get nodes` returns: "The connection to the server was refused." The etcd pod shows Running. The API server pod shows Pending. What are the first 3 things you check?

**Connection to Sprint 16:** "Cluster backed up. Now upgrade it without downtime."

---

### Sprint 16 — kubeadm: Cluster Upgrade 🔨
**Environment:** Multipass VMs (same as Sprint 14)
**Duration:** 35 min
**Done condition:** Control plane upgraded from K8s v1.28 to v1.29. Worker node upgraded. `kubectl get nodes` shows both nodes at v1.29.

**The analogy:**
This is a live system OS upgrade — and it follows the exact same discipline: drain the server (stop new work landing on it), patch it, bring it back online, uncordon it (allow work again). In Autosys, you'd put agents in maintenance mode before patching. `kubectl drain` is that maintenance mode — existing pods are evicted gracefully, no new pods land.

The sequence matters: control plane always upgrades first. Workers follow. Never upgrade workers before the control plane. The control plane can run one minor version ahead of workers — they can operate briefly out of sync.

**What Vela does:**
On control plane:
1. `kubeadm upgrade plan` — see available versions and the upgrade path
2. `apt-mark unhold kubeadm && apt-get install kubeadm=1.29.x-xx`
3. `kubeadm upgrade apply v1.29.x`
4. `kubectl drain [control-plane-node] --ignore-daemonsets --delete-emptydir-data`
5. `apt-mark unhold kubelet kubectl && apt-get install kubelet=1.29.x-xx kubectl=1.29.x-xx`
6. `systemctl daemon-reload && systemctl restart kubelet`
7. `kubectl uncordon [control-plane-node]`

On worker node (via SSH):
8. `apt-get install kubeadm=1.29.x-xx && kubeadm upgrade node`
9. `kubectl drain [worker-node] --ignore-daemonsets --delete-emptydir-data` (from control plane)
10. `apt-get install kubelet=1.29.x-xx kubectl=1.29.x-xx`
11. `systemctl daemon-reload && systemctl restart kubelet`
12. `kubectl uncordon [worker-node]`
13. `kubectl get nodes` — both at v1.29.x

**Key concepts:**
- Upgrade is always one minor version at a time (1.28 → 1.29, not 1.28 → 1.30)
- Sequence: kubeadm upgrade → drain → upgrade kubelet/kubectl → uncordon
- `--ignore-daemonsets`: DaemonSet pods are not evicted (they're replaced)
- `--delete-emptydir-data`: emptyDir volumes are local and will be lost — the flag acknowledges this
- Worker upgrade requires `kubeadm upgrade node` (not `upgrade apply`)
- `apt-mark hold/unhold`: prevents accidental upgrades between steps

**CHEATSHEET items this sprint:**
- Full upgrade sequence (control plane steps numbered)
- Full upgrade sequence (worker steps numbered)
- `kubectl drain [node] --ignore-daemonsets --delete-emptydir-data`
- `kubectl uncordon [node]`
- `kubeadm upgrade plan`

**Connection to Sprint 17:** "Cluster is up to date. Last cluster operations sprint: certificates and security hardening."

---

### Sprint 17 — Certificates + Security: TLS, SecurityContext, Non-Root Containers 🔨
**Duration:** 35 min
**Done condition:** Certificate expiry checked. Certificate renewed. Pod running as non-root with readOnlyRootFilesystem. Pod blocked from privilege escalation.

**The analogy:**
TLS certificates expire. In app support, Vela has probably dealt with certificate expiry alerts — everything stops working and someone scrambles to renew. Kubernetes cluster certificates have a 1-year default expiry. The cluster stops working when they expire. `kubeadm certs renew` is the renewal procedure.

SecurityContext is the container equivalent of running a service as a dedicated non-root Linux user — not running your PostgreSQL as root, not running your API as root. Same principle in K8s. Running as root inside a container is dangerous: if the container is compromised, the attacker has root. SecurityContext locks this down.

**What Vela does:**
1. `kubeadm certs check-expiration` — see all cluster certificate expiry dates
2. `kubeadm certs renew all` — renew all certificates
3. Restart control plane components: move static pod manifests out and back in
4. Write a pod with SecurityContext:
   ```yaml
   securityContext:
     runAsNonRoot: true
     runAsUser: 1000
     readOnlyRootFilesystem: true
     allowPrivilegeEscalation: false
   ```
5. Apply — verify pod runs
6. Try to write to a readonly filesystem from inside the pod — observe the error
7. `kubectl auth can-i --list --as=system:serviceaccount:default:default` — see default SA permissions
8. Create a pod that would require root — observe it rejected by `runAsNonRoot: true`

**Key concepts:**
- Certificate locations: `/etc/kubernetes/pki/` — know what each file is
- `kubeadm certs check-expiration` — required check before exam
- SecurityContext: pod-level (applies to all containers) vs container-level (overrides pod-level)
- `runAsNonRoot`: K8s will reject the pod if the image's default user is root
- `readOnlyRootFilesystem`: the container filesystem is immutable — writes only to mounted volumes
- `allowPrivilegeEscalation: false`: prevents sudo / setuid exploitation
- Privileged containers (`privileged: true`) — know what it does and why it's dangerous

**CHEATSHEET items this sprint:**
- `kubeadm certs check-expiration`
- `kubeadm certs renew all`
- SecurityContext YAML snippet (all four fields)
- Pod-level vs container-level SecurityContext syntax

---

## PHASE 5 — TROUBLESHOOTING GAUNTLET (Sprints 18–20)
**Theme:** Diagnosing and fixing broken systems under time pressure
**Cluster:** `pulsar` — things are already broken when you arrive
**Exit condition:** Vela can diagnose and fix any cluster or application failure within 7 minutes
**Note:** This is Vela's home territory. 13 years of incident management. Let her lead. Hints should be minimal.

---

### Sprint 18 — Troubleshoot Application Failures 🔥
**Runmatic sync:** Runmatic Act 2 Sprint 20 (Capstone) — do that first
**Duration:** 35 min (3 scenarios, ~10 min each)
**Done condition:** All 3 scenarios diagnosed and fixed within time limits. Root cause identified for each, not just the symptom.

**The methodology — state this explicitly:**
When a pod isn't working, always follow this sequence:
1. `kubectl get pod [name]` — what's the status? (Pending, CrashLoopBackOff, ImagePullBackOff, OOMKilled)
2. `kubectl describe pod [name]` — read Events section at the bottom first
3. `kubectl logs [name]` — what does the application say?
4. `kubectl logs [name] --previous` — if it's restarting, what did the previous container say?
5. For Pending: look at the Events for scheduling reasons (resource, taint, affinity)
6. Fix → verify → explain why the fix works

**Scenario 1: CrashLoopBackOff**
> Cluster: `pulsar` | Namespace: `app`
> The `web-server` pod is in CrashLoopBackOff. The application was working yesterday. Find the root cause and fix it. Time: 7 min.
> *(Root cause: wrong command in the pod spec — command points to a non-existent binary)*

**Scenario 2: ImagePullBackOff**
> Cluster: `pulsar` | Namespace: `staging`
> The `payment-processor` pod shows ErrImagePull. The image was just pushed to the registry. Time: 7 min.
> *(Root cause: image tag typo — `nginx:1.24` vs `nginx:1.244`)*

**Scenario 3: Pending — Unschedulable**
> Cluster: `pulsar` | Namespace: `production`
> The `data-pipeline` pod has been Pending for 20 minutes. No resource constraints should be the issue. Time: 7 min.
> *(Root cause: pod has a nodeSelector for `disk=ssd` but no node has that label)*

**Key concepts:**
- CrashLoopBackOff: container starts, crashes immediately, K8s retries with exponential backoff
- ImagePullBackOff: image can't be pulled — tag doesn't exist, registry auth wrong, network issue
- Pending/Unschedulable: resource insufficient, taint not tolerated, nodeSelector doesn't match, PVC not bound
- OOMKilled: container exceeded memory limit — the OS killed it. Solution: raise limit or fix memory leak.
- `kubectl get events --sort-by='.lastTimestamp'` — cluster-wide event stream, sorted
- `kubectl get pod [name] -o yaml` — see the full spec, including fields kubectl describe abbreviates

**CHEATSHEET items this sprint:**
- 5-step diagnosis sequence
- `kubectl logs [pod] --previous` — previous container logs
- `kubectl get events -n [ns] --sort-by='.lastTimestamp'`
- Status → likely cause mapping table

**Break-fix bonus (if 16+/20):**
> Cluster: `pulsar` | A Deployment has 3 replicas but `kubectl get pods` shows only 1 Running, 1 Pending, 1 CrashLoopBackOff — three different failure modes in one Deployment. Each for a different reason. Diagnose all three.

**Connection to Sprint 19:** "Application failures you can fix. Now: the cluster components themselves are broken."

---

### Sprint 19 — Troubleshoot Cluster Component Failures 🔥
**Duration:** 35 min (3 scenarios)
**Done condition:** Diagnosed and fixed kubelet failure, API server misconfiguration, and kube-proxy issue.

**The methodology:**
When cluster components fail, kubectl often stops working entirely. You debug with system tools:
1. `systemctl status kubelet` — is the node agent running?
2. `journalctl -u kubelet -f` — what is kubelet saying?
3. Check static pod manifests: `/etc/kubernetes/manifests/`
4. Check component logs: `kubectl logs -n kube-system [component-pod]` (if API is reachable)
5. `crictl ps` — list running containers at the container runtime level (bypass kubectl entirely)

**Scenario 1: kubelet down on a worker node**
> Cluster: `pulsar` | Time: 7 min
> `kubectl get nodes` shows one worker node in `NotReady` state. New pods are not scheduling there. Diagnose and fix.
> *(Root cause: kubelet service stopped — `systemctl start kubelet` fixes it, but first understand WHY it stopped)*

**Scenario 2: API server misconfiguration**
> Cluster: `pulsar` | Time: 10 min
> `kubectl get nodes` returns "connection refused". The API server pod is not running. Find the configuration error and fix it.
> *(Root cause: wrong etcd endpoint in API server static pod manifest — fix the flag and wait for kubelet to restart the static pod)*

**Scenario 3: Pod stuck due to kube-proxy**
> Cluster: `pulsar` | Time: 8 min
> Pods are running, services exist, but pod-to-pod traffic via Service is intermittently failing. DNS works. Direct pod IPs work. Services don't.
> *(Root cause: kube-proxy DaemonSet has wrong ConfigMap reference — iptables rules not being updated)*

**Key concepts:**
- `systemctl status kubelet`, `journalctl -u kubelet` — non-negotiable first steps on NotReady node
- Static pod manifests: any error in `/etc/kubernetes/manifests/` stops that component
- `crictl` — when kubectl doesn't work, use the container runtime directly
- Component health: `kubectl get componentstatuses` (deprecated but still works on exam)
- `kube-proxy` is a DaemonSet — a bug there affects ALL nodes simultaneously
- kubeconfig corruption: `kubectl get nodes` works from node A, not node B → check `/etc/kubernetes/admin.conf`

**CHEATSHEET items this sprint:**
- `systemctl status kubelet && journalctl -u kubelet --no-pager | tail -20`
- Static pod manifest location: `/etc/kubernetes/manifests/`
- `crictl ps`, `crictl logs [container-id]`
- `kubectl get cs` (componentstatuses)
- API server flags to know: `--etcd-servers`, `--advertise-address`

**Connection to Sprint 20:** "Components fixed. Last gauntlet: networking failures."

---

### Sprint 20 — Troubleshoot Networking Failures 🔥
**Duration:** 35 min (3 scenarios)
**Done condition:** DNS failure diagnosed. Service unreachable due to selector mismatch diagnosed. NetworkPolicy blocking traffic diagnosed.

**The methodology:**
Networking failures in K8s have a specific debugging ladder:
1. Can the pod reach the internet? (`kubectl exec [pod] -- curl google.com`)
2. Can pods in the same namespace reach each other by IP? (`kubectl exec [pod] -- curl [pod-ip]`)
3. Can pods reach each other via Service? (`kubectl exec [pod] -- curl [svc-name].[ns]`)
4. Is DNS resolving? (`kubectl exec [pod] -- nslookup [svc-name]`)
5. Are there NetworkPolicies blocking traffic? (`kubectl get networkpolicy -A`)

**Scenario 1: CoreDNS broken**
> Cluster: `pulsar` | Time: 8 min
> All pods can reach each other by IP but service name resolution fails. `nslookup kubernetes.default` from inside a pod returns "server can't find kubernetes.default: NXDOMAIN". DNS is broken.
> *(Root cause: CoreDNS ConfigMap has wrong upstream DNS — fix the Corefile in the ConfigMap)*

**Scenario 2: Service not routing**
> Cluster: `pulsar` | Time: 7 min
> Service `api-svc` exists. Pods are running. `curl api-svc` from another pod fails with "connection refused". `kubectl get endpoints api-svc` shows `<none>`.
> *(Root cause: Service selector `app=api` but pods are labeled `app=api-server` — selector mismatch)*

**Scenario 3: NetworkPolicy blocking unexpectedly**
> Cluster: `pulsar` | Time: 10 min
> A NetworkPolicy was added to the `payments` namespace for security. Now the `payments-api` pod can't reach the `auth-service` in the `auth` namespace, even though there's supposed to be an allow rule.
> *(Root cause: NetworkPolicy allows pods from `auth` namespace but the namespaceSelector uses a label that isn't on the `auth` namespace — add the label)*

**Key concepts:**
- The networking debugging ladder (run through it in order, every time)
- `kubectl get endpoints [svc]` — the fastest way to detect selector mismatches
- CoreDNS ConfigMap: `kubectl get configmap coredns -n kube-system -o yaml`
- `kubectl exec [pod] -- nslookup [service].[namespace].svc.cluster.local`
- NetworkPolicy: when you have overlapping policies, use `kubectl describe networkpolicy -A` to read them all
- namespaceSelector requires a label on the namespace object itself — check with `kubectl get ns --show-labels`

**CHEATSHEET items this sprint:**
- Full networking debug ladder (5 steps)
- `kubectl get endpoints [svc-name] -n [ns]`
- `kubectl exec [pod] -- nslookup [svc].[ns].svc.cluster.local`
- `kubectl get networkpolicy -A`
- `kubectl get ns --show-labels`

---

## PHASE 6 — FINAL PREP (Sprints 21–22)
**Theme:** Exam simulation, gap analysis, speed maximization
**Exit condition:** Vela completes a full mock exam in under 2 hours with passing score

---

### Sprint 21 — killer.sh Mock Exam 1 + Gap Analysis 🔥
**Duration:** 2 hours (exam simulation) + 30 min gap analysis
**Done condition:** Mock exam completed. Top 3 weak areas identified. Targeted drill plan for each.

**The scenario:**
This is the real exam, simulated. No help. No notes (except CHEATSHEET.md which you review before starting). Set a 2-hour timer. Complete as many questions as possible.

**What Vela does:**
1. Review CHEATSHEET.md for 15 minutes — refresh muscle memory
2. Run EXAM_SETUP.md commands in the mock terminal
3. Take the full killer.sh mock exam — 2 hours, no interruptions
4. After time expires: mark each question as Correct / Incorrect / Skipped
5. For each incorrect/skipped: identify whether the failure was conceptual, execution, or time management
6. Rank the 3 weakest areas by score impact

**Post-exam analysis Claude will run:**
- Which topics produced the most errors?
- Were errors due to missing knowledge or insufficient speed?
- Which 3 topics need targeted sprint-level drilling before Sprint 22?

**What Claude writes:**
- SCORE.md structured as a gap analysis, not a standard sprint score
- Targeted drill plan for each weak area
- Updated PROGRESS.md with exam readiness assessment

---

### Sprint 22 — killer.sh Mock Exam 2 + Final Review 🔥
**Duration:** 2 hours (exam simulation) + 45 min final review
**Done condition:** Mock exam score improved from Sprint 21. All commands.sh files reviewed. Ready.

**What Vela does:**
1. Targeted drills on Sprint 21's 3 weak areas — 30 minutes, timed
2. Review ALL 22 commands.sh files — refresh the complete command history
3. Take killer.sh mock exam 2
4. Compare score to Sprint 21

**After Sprint 22:**
- No new concepts
- Days 43–45: review CHEATSHEET.md and notes.md only
- Sleep before exam day
- On exam day: run EXAM_SETUP.md commands in the first 60 seconds

**What Claude writes:**
- Final SCORE.md with exam readiness verdict
- Updated PROGRESS.md: `EXAM_READY: true` (or specific areas still needed)
- Final CHEATSHEET.md review — add anything missed

---

## CKA Domain Coverage Summary

| Sprint | Topics | Domain |
|--------|--------|--------|
| 01 | K8s architecture, KinD, kubectl | Cluster Architecture (25%) |
| 02 | Pods | Workloads (15%) |
| 03 | Deployments, rollouts | Workloads (15%) |
| 04 | Namespaces, contexts, exam setup | Cluster Architecture (25%) |
| 05 | Services, CoreDNS | Services & Networking (20%) |
| 06 | ConfigMaps, Secrets | Workloads (15%) |
| 07 | RBAC, ServiceAccounts | Cluster Architecture (25%) |
| 08 | DaemonSets, Jobs, CronJobs, Static Pods | Workloads (15%) |
| 09 | Multi-container pods | Workloads (15%) |
| 10 | PV, PVC, StorageClass | Storage (10%) |
| 11 | Taints, tolerations, affinity | Workloads (15%) |
| 12 | Resource requests, quotas | Workloads (15%) |
| 13 | Ingress, NetworkPolicies | Services & Networking (20%) |
| 14 | kubeadm install | Cluster Architecture (25%) |
| 15 | etcd backup/restore | Cluster Architecture (25%) |
| 16 | Cluster upgrade | Cluster Architecture (25%) |
| 17 | Certificates, SecurityContext | Cluster Architecture (25%) |
| 18 | Troubleshoot app failures | Troubleshooting (30%) |
| 19 | Troubleshoot cluster components | Troubleshooting (30%) |
| 20 | Troubleshoot networking | Troubleshooting (30%) |
| 21 | Mock exam 1 | All domains |
| 22 | Mock exam 2 + final review | All domains |

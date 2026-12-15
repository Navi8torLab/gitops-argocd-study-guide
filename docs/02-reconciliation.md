# 2 — Applications and reconciliation

An Application CR identifies a project, source and destination. `repoURL` is the repository, `targetRevision` a branch/tag/commit (chart version for a chart repository), `path` a directory within Git, and `destination.server` the target Kubernetes API. The in-cluster server is `https://kubernetes.default.svc`. Namespace defaults apply to namespaced objects without an explicit namespace.

Read [the dev Application](../argocd/children/web-dev.yaml). The actual manifests live elsewhere, so the Application is a pointer rather than the workload itself.

| Source | Rendering |
|---|---|
| Plain YAML | Read manifests from directory; recursion is opt-in |
| Helm | Template chart with values; Argo CD owns lifecycle, not Helm install/upgrade |
| Kustomize | Build base plus overlays; patches and replicas alter output |
| Multiple sources | Combine rendered outputs, e.g. external chart and Git values; duplicate identities require care |

```bash
kubectl kustomize applications/web/overlays/dev
helm template helm-web applications/helm-web
argocd app manifests web-dev
argocd app diff web-dev
```

![Reconciliation](../diagrams/03-sync.png)

## Sync and health are independent

| Status | Meaning |
|---|---|
| Synced | Tracked desired and live resources match under comparison rules |
| OutOfSync | Differences or missing/extra tracked objects |
| Unknown | Comparison could not establish state |
| Healthy | Resource health assessments pass |
| Progressing | Resource is converging |
| Degraded | Resource reports failure or degraded condition |
| Missing | Expected resource does not exist |

A Deployment with an invalid image may be Synced but unhealthy. A healthy application may be OutOfSync when a new Git revision is waiting for approval.

## Sync policy

Manual sync is an explicit operation. Automated sync acts on detected desired-state differences. Self-heal additionally corrects live changes against the desired revision. Prune deletes tracked resources removed from desired state; leave disabled initially and inspect deletions before enabling. `allowEmpty` permits an empty desired application under automated pruning; avoid casually enabling it. Retry defines retry limits and backoff for failed operations. `CreateNamespace=true` creates the destination namespace when permitted. Refresh recomputes comparison; sync changes cluster state. Hard refresh also invalidates manifest cache.

The standard reconciliation configuration commonly uses 120 seconds plus up to 60 seconds jitter; webhook and version/configuration differences affect latency. Self-heal is asynchronous. See [official policy](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/).

## Ordering and deletion

Hooks use `argocd.argoproj.io/hook: PreSync`, `Sync`, or `PostSync` for tasks such as migrations or smoke checks. Waves use `argocd.argoproj.io/sync-wave: "-1"` and lower waves go first within a phase; health gates may block progress. Waves in one Application do not automatically guarantee readiness across independent Applications. Child Application health needs explicit design. Use a staged bootstrap for CRDs and dependent controllers. Do not casually use force or replace sync options: they can recreate resources.

Application deletion is separate from pruning; cascading deletion depends on the resources finalizer. Review PVCs, retention policies and shared resources before deletion.

## Rollback

Prefer a reviewed `git revert` of the faulty configuration commit followed by reconciliation. Argo CD history rollback is an operational alternative when automated sync is disabled, but Git must also be corrected or the bad desired state may return. Neither method restores databases or PV contents.

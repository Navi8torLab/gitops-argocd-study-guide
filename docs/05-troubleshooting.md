# 5 — Troubleshooting and quick reference

Start with the Application status, distinguish comparison from sync from runtime failures, and inspect the relevant controller. Do not blindly restart or force-sync.

| Symptom | Investigation | Likely correction |
|---|---|---|
| ComparisonError | repo-server logs, repo URL, revision, path | Correct path, credentials or rendering errors |
| Git TLS error | repo trust and certificate chain | Import approved CA; preserve verification |
| Permission denied | AppProject, Kubernetes RBAC, admission events | Grant only required access |
| OutOfSync repeatedly | app diff, mutating controllers, HPA | Remove competing writers; narrowly ignore appropriate fields |
| Synced/Degraded | Deployment events, Pods, probes | Fix image, configuration or runtime issue in Git |
| Pending Pod | describe Pod, node resources, taints, PVC | Correct scheduling/storage configuration |
| CRD missing | kubectl get crd, controller readiness | Install CRD first; stage dependent sync |
| Stuck wave | inspect hook jobs and resource health | Fix failing prerequisite or hook |
| Auto-sync not acting | inspect sync policy, conditions, prior failures | Enable correct policy; fix underlying errors and retry |
| Deleted Git resource remains | prune setting and resource tracking | Review then prune explicitly |
| Service unreachable | Service selector, endpoints, probes | Correct selectors or readiness |

```bash
kubectl -n argocd describe application web-dev
kubectl -n argocd logs deploy/argocd-repo-server --tail=100
kubectl -n argocd logs statefulset/argocd-application-controller --tail=100
kubectl -n gitops-dev get events --sort-by=.metadata.creationTimestamp
kubectl -n gitops-dev get pods,deploy,svc,endpointslices
argocd app get web-dev --hard-refresh
argocd app diff web-dev
argocd app sync web-dev
argocd app wait web-dev --sync --health --timeout 180
argocd app history web-dev
argocd repo list
argocd cluster list
```

Deployment/statefulset names assume standard installation. Adjust for Helm release naming. For HPA ownership of replicas, consider removing the fixed replica declaration or narrowly ignoring `/spec/replicas` for the Deployment; `RespectIgnoreDifferences=true` may be needed during sync, and initial resource creation behaves differently. Do not ignore whole resource specs to make the UI green.

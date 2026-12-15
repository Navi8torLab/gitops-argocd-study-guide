# Hands-on labs

Complete the README quick start first. Use a disposable cluster and confirm context before each change. Commands assume you are in the repository root. If using the CLI, log in to the forwarded server first (self-signed lab only: `argocd login localhost:8443 --insecure`).

## Lab 1 — Bootstrap and inspect

Run `make bootstrap`, sync `gitops-root` via UI or `argocd app sync gitops-root`. Sync `web-prod` manually. Observe `kubectl -n argocd get applications` and `kubectl -n gitops-dev rollout status deployment/web`. Expected: dev one replica, prod two after sync; both eventually Synced/Healthy if images and scheduling work. Inspect `kubectl -n argocd get application web-dev -o yaml`.

## Lab 2 — Git-driven scale

Edit `applications/web/overlays/dev/kustomization.yaml`, changing count from 1 to 2. Run:

```bash
kubectl kustomize applications/web/overlays/dev
git add applications/web/overlays/dev/kustomization.yaml
git commit -m 'Scale dev web to two'
git push
argocd app get web-dev --refresh
kubectl -n gitops-dev get deploy,pods -w
```

Expected: Argo CD applies the new Deployment replica count without CI accessing Kubernetes.

## Lab 3 — Drift/self-heal

```bash
kubectl -n gitops-dev scale deployment web --replicas=3
kubectl -n gitops-dev get deployment web -w
```

Expected: live count returns to the Git value once reconciliation completes. Compare with `web-prod` (manual sync); it will not automatically repair a similar manual scale. Restore prod with `argocd app sync web-prod` after testing.

## Lab 4 — Manual production promotion

Change prod overlay count to 3, commit and push. Refresh `web-prod`. Expected: OutOfSync until manual sync, while current workloads can remain Healthy. Review `argocd app diff web-prod`, sync, then check rollout. Revert the change in Git to restore two replicas.

## Lab 5 — Synced but unhealthy

Add the following to the dev overlay and push a commit:

```yaml
images:
- name: nginx
  newTag: intentionally-nonexistent-lab-tag
```

Inspect `kubectl -n gitops-dev get pods`, `kubectl -n gitops-dev describe pod POD_NAME` and Application status. The manifest may be Synced while rollout is Progressing or eventually Degraded. Revert the test commit with `git revert COMMIT_SHA` and push. Verify recovery.

## Lab 6 — Pruning safely

Add a disposable ConfigMap `lab-prune` to `applications/web/base` and list its filename in the base kustomization. Commit and push; sync prod if desired. Remove the file AND its resource entry, commit and push. Dev's auto-prune is disabled, so the tracked ConfigMap remains and can appear OutOfSync. Review `argocd app diff web-dev`, then explicitly run `argocd app sync web-dev --prune` only after verifying the deletion list. Expected: ConfigMap removed. Repeat for prod only if it was synced earlier.

## Lab 7 — Helm

```bash
helm lint applications/helm-web
helm template helm-web applications/helm-web
kubectl apply -f examples/helm-app.yaml
argocd app sync helm-web
kubectl -n gitops-helm get deploy,svc
```

Expected: rendered chart deployed; Helm release records are not created by Argo CD. Change values in Git to scale, push, and sync again.

## Lab 8 — ApplicationSet

```bash
kubectl apply -f examples/applicationset.yaml
kubectl -n argocd get applicationsets,applications
argocd app sync set-dev
argocd app sync set-prod
```

Expected: two generated Applications with distinct namespaces. Do not edit generated Application specs directly; edit the generator template.

## Lab 9 — Service test

```bash
kubectl -n gitops-dev port-forward svc/web 8080:80
```

In another terminal `curl http://localhost:8080/`. Expected: nginx welcome page. Check EndpointSlices if it fails.

## Lab 10 — Recovery and cleanup

Use `git log --oneline`, `argocd app history web-dev`, and a reviewed Git revert to recover a broken release. To clean up, first delete the root Application (no cascading finalizer in this example), then delete the ApplicationSet if created, then remaining lab Applications with `--cascade=false` using the Argo CLI. Verify no lab Application remains before deleting only lab namespaces: gitops-dev, gitops-prod, gitops-helm, gitops-set-dev, gitops-set-prod. Deleting namespaces destroys their workloads and data. Remove AppProject `lab` after children are gone. Do not uninstall shared Argo CD.

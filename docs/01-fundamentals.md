# 1 — Foundations and architecture

GitOps is an operating model in which desired state is declarative, versioned and immutable in history, retrieved automatically, and continuously reconciled. Git is the authoritative record of intended configuration; Kubernetes is the running state. Argo CD is a Kubernetes-native continuous delivery controller, not a build system.

| Component | Responsibility |
|---|---|
| Git/GitHub | Version manifests, review pull requests, audit changes |
| CI | Test code, build and scan images, publish immutable artifacts |
| Container registry | Store images; kubelet pulls them at runtime |
| Argo CD | Render, compare, synchronize, report status |
| Kubernetes API server | Authenticate, authorize, validate and persist API objects |
| Kubernetes controllers | Reconcile Deployments, ReplicaSets and other resources |
| Scheduler and kubelet | Select a node and start containers through CRI |

![Architecture](../diagrams/02-architecture.png)

## Argo CD components

- `argocd-server`: UI, REST/gRPC interface, authentication and authorization; not the Kubernetes API server.
- `argocd-repo-server`: fetches source revisions, generates manifests using Helm, Kustomize, plain YAML or plugins; caches results.
- `argocd-application-controller`: reads Application CRs, requests manifests, watches target APIs, compares and applies resources. Maintains status.
- Redis: disposable cache, not the authoritative store for Applications.
- Dex: optional identity integration; direct OIDC is also possible.
- ApplicationSet controller: generates Application objects from templates and generators.
- Notifications controller: sends configured alerts about application events.

## Trace a deployment

A pull request changes replicas from one to two. Once merged, Argo CD discovers the revision via periodic refresh or webhook-triggered refresh. The repo server renders the overlay. The application controller detects the difference, and if sync is requested or enabled, submits a Deployment update to the target Kubernetes API. Admission and RBAC must permit it. The Deployment controller scales its ReplicaSet; scheduler binds the new Pod and kubelet pulls the image. Argo CD observes status, not container execution directly. Git does not initiate a kubectl session. A webhook accelerates refresh but does not replace reconciliation or authorize deployment.

Inspect the components:

```bash
kubectl -n argocd get deploy,sts,svc,pods
kubectl -n argocd get applications,appprojects,applicationsets
kubectl get crd applications.argoproj.io
```

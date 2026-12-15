# GitOps with Argo CD, Git and Kubernetes

**Navi8torLab | Learn • Experiment • Automate**

A practical learning repository for platform engineers, from declarative deployment to multi-environment reconciliation.

![GitOps overview](diagrams/01-overview.png)

## Learning path

1. [Core concepts and architecture](docs/01-fundamentals.md)
2. [Applications, rendering and reconciliation](docs/02-reconciliation.md)
3. [Repository patterns and CI/CD](docs/03-patterns.md)
4. [Security, operations and production](docs/04-production.md)
5. [Hands-on labs](labs/README.md)
6. [Troubleshooting and quick reference](docs/05-troubleshooting.md)
7. [Quiz and interview preparation](docs/06-review.md)

## Repository layout

```text
gitops-argocd-study-guide/
├── README.md
├── Makefile
├── bootstrap/root-app.yaml
├── argocd/
│   ├── projects/lab.yaml
│   └── children/              # dev and prod Applications
├── applications/
│   ├── web/base/              # reusable Kubernetes YAML
│   ├── web/overlays/{dev,prod}/
│   └── helm-web/              # local Helm chart
├── examples/                 # plain YAML, Helm Application, ApplicationSet
├── diagrams/
├── docs/
├── labs/
└── scripts/set-repo-url.py
```

The reference-layout illustration is a conceptual larger platform, not the exact runnable tree. The sync illustration simplifies status: Synced does not imply Healthy; rollback via Git requires a new desired-state revision and is not automatic health-based rollback.

## Quick start

Use a disposable cluster with working DNS, outbound Git and registry access, kubectl, Git, Python 3, make, optional Helm and Argo CD CLI. Existing Argo CD users should skip installation. Confirm context first.

```bash
kubectl config current-context
kubectl get nodes
python3 scripts/set-repo-url.py https://github.com/YOUR-USERNAME/gitops-argocd-study-guide.git
```

Create an empty GitHub repository with that name (public for simplest lab, or private with repository credentials configured). Push the edited files before bootstrapping:

```bash
git init -b main
git add .
git commit -m "Initial GitOps lab"
git remote add origin https://github.com/YOUR-USERNAME/gitops-argocd-study-guide.git
git push -u origin main
make install
kubectl -n argocd get pods -w
```

`stable` is a moving upstream reference for learning; set `ARGOCD_REF` to a reviewed release tag for repeatability. The install uses server-side apply with force-conflicts; do not run over an existing installation without reviewing ownership. Once components are ready:

```bash
make bootstrap
make ui
```

In another terminal retrieve the temporary password locally:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d; echo
```

Visit https://localhost:8443 (lab self-signed certificate), log in as admin, sync `gitops-root` manually, then sync `web-prod` manually. `web-dev` auto-syncs. Change the initial password and remove the initial-admin secret after rotation. Do not expose the UI publicly. Run `make status` and follow the labs.

## References

- [OpenGitOps principles](https://opengitops.dev/)
- [Argo CD getting started](https://argo-cd.readthedocs.io/en/stable/getting_started/)
- [Argo CD automated sync](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/)
- [Argo CD documentation](https://argo-cd.readthedocs.io/en/stable/)
- [Kubernetes documentation](https://kubernetes.io/docs/)

Lab examples are educational, not a hardened production distribution. No live cluster validation was performed.

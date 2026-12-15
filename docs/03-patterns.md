# 3 — Repository design and delivery patterns

![Conceptual platform layout](../diagrams/04-reference-layout.png)

## Single Application vs App of Apps vs ApplicationSet

A single Application manages one source/destination combination. App of Apps uses a root Application whose rendered resources are explicitly defined child Applications. It does not discover arbitrary folders by itself. In this repository the root points only to `argocd/children`, avoiding accidental application of docs or workload manifests. Install the AppProject before syncing the root. The root uses the default project and is an admin-level operation: tightly restrict writes to its source.

ApplicationSet generates Applications from list, Git, cluster or matrix generators. The sample list generator creates two additional Applications in separate namespaces so they do not compete with the root children. Generators can fan out across registered clusters; template changes or removal of generator inputs may delete Applications, depending on policy. Review before applying.

## CI/CD end-to-end

1. Developer changes source code and opens PR.
2. CI tests, builds, scans and pushes an image with unique tag/digest.
3. CI or a release engineer opens a GitOps PR updating the image reference.
4. Review and merge to the dev overlay; Argo CD reconciles.
5. Promote the same tested digest to production by PR; sync after approval.
6. Observe rollout, metrics and logs; revert Git if necessary.

Argo CD does not normally build images or detect a changed mutable image tag as a new manifest revision. Image updater tools can automate Git updates but are separate components. Avoid CI kubectl deployments to Argo-managed resources; that introduces competing writers.

## Environment strategy

Use directories for dev/prod and reusable base manifests. Separate repos can isolate permissions and release cadence; branches can represent environments but may diverge. Use AppProjects and Kubernetes RBAC for boundaries, not merely directories. For multi-cluster deployments register targets with least privilege, check API connectivity and TLS trust. `argocd cluster add CONTEXT` may create broad permissions by default; inspect before using it in production.

## Helm and Kustomize

For a chart in Git set source.path. For a chart repository use source.chart and source.targetRevision instead. Pin versions; render locally with values. A Kustomize overlay may alter replicas, resources, images and namespace without duplicating the base. Never let two Applications own the same object identity (group/kind/namespace/name). Use separate namespace or resource names.

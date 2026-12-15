# 4 — Security, operations and production

## Trust boundaries

Developer -> Git: SSH or HTTPS, branch protection, required review, CI checks. Argo CD -> Git: read-only deploy key or scoped token, TLS verification or SSH known_hosts. Argo CD -> Kubernetes: service account or registered-cluster credentials, Kubernetes RBAC and admission. UI -> Argo CD: TLS, SSO/OIDC and Argo CD RBAC. AppProjects constrain allowed repositories, destinations and resource types; they do not replace Kubernetes RBAC. Protect the `argocd` namespace and privileged root Application repository.

For private repositories add a scoped credential through Argo CD settings or `argocd repo add` using approved credential handling. Do not commit tokens, kubeconfigs, raw Secrets or their base64 representation. Use External Secrets Operator with Vault KV v2 and Kubernetes auth, or encrypted secret workflows. With ESO, Argo CD deploys ExternalSecret objects and ESO owns generated Secrets; configure project permissions for those CRs explicitly. Install CRDs and controller first, configure provider auth/trust, then secret consumers. Git should contain references, not plaintext values.

For the lab, use loopback port-forward. For a shared Gateway deployment at argocd.lab.local, use trusted cert-manager TLS and a supported HTTPRoute configuration, verify HTTP and gRPC handling (CLI grpc-web where appropriate). Do not disable backend TLS without evaluating the trust boundary. This lab does not install Gateway API, Vault or ESO.

## Reliability

Use resource requests/limits, HA installation where needed, PDBs and scheduling across failure domains. Redis is a cache; back up Application/AppProject/ApplicationSet objects, settings and credentials securely, plus Git and workload data separately. Test recovery on a clean cluster. Git alone cannot restore PV or database data. Monitor controller queue, reconciliation errors, repository render latency, API connectivity, sync failures and unhealthy resources. Configure notifications and ownership. Plan upgrades with compatibility checks and tested backups.

## Air-gapped deployment

Mirror Argo CD images, workload images, Git repos, Helm charts and dependencies to reachable internal endpoints. Pin image digests and chart/release versions. Mirror installation YAML and rewrite image locations. Import approved CA chains and configure registry pull credentials. Validate DNS and network routes from repo-server to Git/chart servers and controller to target API; kubelets need registry access. Avoid assuming that the developer workstation's proxy also applies to pods.

## Production checklist

- Protect main and require review for privileged changes.
- Pin tested releases and image digests; scan and verify provenance.
- Scope projects, repo credentials and cluster RBAC.
- Separate application ownership and production approvals.
- Review pruning and deletion; protect persistent resources.
- Test rollback, database migration compatibility and backups.
- Monitor and alert; document break-glass changes and reconcile them back to Git.

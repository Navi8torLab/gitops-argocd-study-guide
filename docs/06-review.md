# 6 — Quiz and interview practice

Try answering before reading the answer key.

1. What are the four GitOps principles?
2. Which component fetches Git and renders manifests?
3. Which component compares and applies resources?
4. Does Git push directly to the Kubernetes API?
5. How does a webhook change the process?
6. What is the difference between Synced and Healthy?
7. Why does a manually scaled Deployment revert?
8. What happens when prune is disabled?
9. Does Argo CD run Helm install for a Helm source?
10. How is App of Apps different from ApplicationSet?
11. Why is a root Application privileged?
12. How do you promote a build safely?
13. How do you roll back a bad release?
14. Why is Git not a complete backup?
15. How do AppProjects differ from Kubernetes RBAC?
16. What can cause a persistent comparison error?
17. How do you avoid plaintext secrets in Git?
18. Why can a new image under the same tag go unnoticed?
19. How do you order CRDs and custom resources?
20. What breaks when Git is unavailable?

## Answer key

1. Declarative, versioned and immutable, pulled automatically, continuously reconciled.
2. Repository server.
3. Application controller.
4. No; Argo CD accesses Git and the Kubernetes API separately.
5. It requests an earlier refresh; authorization and sync policy still apply.
6. Configuration match versus operational health assessment.
7. Self-heal reconciles to Git if enabled and permitted.
8. Removed tracked resources can remain until an explicit prune.
9. No; Helm renders templates, Argo manages resource lifecycle.
10. Explicit child Application manifests versus generated Applications.
11. It can create Applications in the control namespace with powerful destinations.
12. Promote the same immutable image digest via reviewed GitOps changes.
13. Revert the desired-state commit, sync, verify; handle data migrations separately.
14. It does not capture live credentials, PV contents or database state automatically.
15. Projects constrain Argo operations; Kubernetes RBAC authorizes API requests.
16. Wrong paths, missing revisions, bad templates, credentials or TLS.
17. Reference an external secret manager or use an approved encrypted-secret workflow.
18. Desired manifest does not change; use immutable references.
19. Stage prerequisites and use waves within a single Application where appropriate.
20. Existing workloads generally continue; fresh rendering/sync may fail or use cached data, depending on operation and cache state.

## Interview scenario

Explain a Git commit all the way to a running Pod, including image registry, repo-server, controller, API server, Deployment controller, scheduler and kubelet. Then explain the difference between a failed comparison, a failed sync and a failed rollout. A strong answer identifies which logs and API objects to inspect before making changes.

ARGOCD_REF ?= stable
.PHONY: install bootstrap status ui validate
install:
	kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
	kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/$(ARGOCD_REF)/manifests/install.yaml
bootstrap:
	kubectl apply -f argocd/projects/lab.yaml
	kubectl apply -f bootstrap/root-app.yaml
status:
	kubectl get applications -n argocd
	kubectl get pods -n gitops-dev
	kubectl get pods -n gitops-prod
ui:
	kubectl -n argocd port-forward svc/argocd-server 8443:443
validate:
	kubectl kustomize applications/web/overlays/dev >/dev/null
	kubectl kustomize applications/web/overlays/prod >/dev/null
	helm lint applications/helm-web
	helm template helm-web applications/helm-web >/dev/null

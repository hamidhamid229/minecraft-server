NAMESPACE ?= minecraft
KUBECTL  ?= kubectl

.PHONY: apply delete status logs port-forward rcon help

help:
	@echo "Targets:"
	@echo "  make apply         Apply all manifests (kustomize)"
	@echo "  make delete        Delete the Minecraft namespace"
	@echo "  make status        Show pods, PVC, and service"
	@echo "  make logs          Tail server logs"
	@echo "  make port-forward  Forward 25565 to localhost"
	@echo "  make rcon          Open an interactive RCON shell"

apply:
	$(KUBECTL) apply -k .

delete:
	$(KUBECTL) delete namespace $(NAMESPACE) --ignore-not-found

status:
	$(KUBECTL) get pods,pvc,svc -n $(NAMESPACE)
	@echo ""
	$(KUBECTL) get endpoints -n $(NAMESPACE) minecraft 2>/dev/null || true

logs:
	$(KUBECTL) logs -n $(NAMESPACE) -l app.kubernetes.io/name=minecraft -f --tail=100

port-forward:
	$(KUBECTL) port-forward -n $(NAMESPACE) svc/minecraft 25565:25565

rcon:
	$(KUBECTL) exec -it -n $(NAMESPACE) statefulset/minecraft -- rcon-cli

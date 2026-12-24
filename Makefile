# Molecule Systemd Images
# The list of images comes from versions.json. Run "make help" for the targets.

export CONTAINER_ENGINE ?= podman
export REGISTRY ?= docker.io
export NAMESPACE ?= mpaivabarbosa

DISTROS := $(shell python3 scripts/images.py distros)
IMAGES = $(REGISTRY)/$(NAMESPACE)/molecule-systemd-*

.DEFAULT_GOAL := build
.PHONY: build build-frozen $(DISTROS) test readme check list sizes clean clean-dangling login help

build: ## Build all supported images
	./scripts/build-all.sh

build-frozen: ## Build all images, including end-of-life releases
	./scripts/build-all.sh --all

# CentOS only has a frozen release, so asking for it by name builds that one
centos: ARGS = --all
$(DISTROS):
	./scripts/build-all.sh $(ARGS) $@

test: ## Smoke test and run Molecule, e.g. make test IMAGE=ubuntu:24.04
	@test -n "$(IMAGE)" || { echo "Usage: make test IMAGE=ubuntu:24.04"; exit 1; }
	./scripts/test-image.sh $(subst :, ,$(IMAGE))
	./scripts/molecule-test.sh $(subst :, ,$(IMAGE))

readme: ## Update README.md and docs/dockerhub from versions.json
	python3 scripts/images.py readme

check: ## Check that the generated files are up to date
	python3 scripts/images.py readme --check

list: ## List built images
	@$(CONTAINER_ENGINE) images $(IMAGES)

sizes: ## Show image sizes
	@$(CONTAINER_ENGINE) images --format "table {{.Repository}}:{{.Tag}}\t{{.Size}}" $(IMAGES)

clean: ## Remove all built images
	@$(CONTAINER_ENGINE) rmi -f $$($(CONTAINER_ENGINE) images -q $(IMAGES) 2>/dev/null) 2>/dev/null || true

clean-dangling: ## Remove dangling images
	@$(CONTAINER_ENGINE) image prune -f

login: ## Log in to the registry
	@$(CONTAINER_ENGINE) login $(REGISTRY)

help: ## Show this help
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/' | expand -t 18
	@echo "One distribution: make $(firstword $(DISTROS)), and so on for: $(wordlist 2,99,$(DISTROS))"
	@echo "Variables: CONTAINER_ENGINE=$(CONTAINER_ENGINE) REGISTRY=$(REGISTRY) NAMESPACE=$(NAMESPACE)"

.EXPORT_ALL_VARIABLES:
IMAGE_NAME=ghcr.io/mklbravo/devimage

.PHONY: help
help: ## Display all available targets
	@grep -E '^[a-zA-Z0-9._-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[32m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: build
build: ## Build the local development image with the dev tag
	docker build $(if $(filter 1,$(NO_CACHE)),--no-cache) --force-rm --file Dockerfile --tag "$(IMAGE_NAME):dev" .

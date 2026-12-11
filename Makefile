.EXPORT_ALL_VARIABLES:
IMAGE_NAME=ghcr.io/mklbravo/devimage

.PHONY: help
help: ## Display all available targets
	@grep -E '^[a-zA-Z0-9._-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[32m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: build
build: ## Build the development image - Usage: make build TAG=debian-13
	@if [ -z "$(TAG)" ]; then \
		echo "Error: TAG is required"; \
		echo "Usage: make build TAG=\"<tag-name>\""; \
		exit 1; \
	fi
	docker build --no-cache --force-rm --file Dockerfile --tag "$(IMAGE_NAME):$(TAG)" .

.PHONY: build-debian-13
build-debian-13: ## Build the development image with the debian-13 tag
	$(MAKE) build TAG=debian-13

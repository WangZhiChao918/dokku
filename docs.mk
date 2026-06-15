DOCS_PREVIEW_PORT ?= 3487

.PHONY: docs-build-image
docs-build-image:
	docker build -f docs/_build/Dockerfile --progress plain -t app/mkdocs .

.PHONY: docs-build
docs-build:
	@docker run --rm -p 3487:3487 -v "$(PWD):/usr/src/source" --name docs-serve app/mkdocs build

.PHONY: docs-serve
docs-serve:
	docker run --rm -p 3487:3487 -v "$(PWD):/usr/src/source" --name docs-serve app/mkdocs serve

.PHONY: docs-deps
docs-deps:
	@docker run --rm -p 3487:3487 -v "$(PWD):/usr/src/app" app/mkdocs deps

.PHONY: docs-enter
docs-enter:
	docker exec -it docs-serve bash

.PHONY: docs-preview
docs-preview: docs-build-image
	@docker rm -f docs-preview 2>/dev/null || true
	@echo ""
	@echo "  Dokku documentation preview"
	@echo "  =========================="
	@echo "  URL: http://localhost:$(DOCS_PREVIEW_PORT)"
	@echo ""
	@echo "  Press Ctrl+C to stop the server."
	@echo ""
	@docker run --rm -p $(DOCS_PREVIEW_PORT):3487 -v "$(PWD):/usr/src/source" --name docs-preview app/mkdocs serve

.PHONY: docs-preview-stop
docs-preview-stop:
	@docker rm -f docs-preview 2>/dev/null && echo "Stopped docs-preview container." || echo "No docs-preview container running."

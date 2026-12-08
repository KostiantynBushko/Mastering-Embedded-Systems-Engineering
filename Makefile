# Mastering Embedded Systems Engineering - developer tooling
#
# Run `make help` for a list of targets.

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c

MODULE_DIR   := modules
LAB_DIR      := labs
INDEX_FILE   := docs/INDEX.md
MARKDOWNLINT := npx --yes markdownlint-cli

.DEFAULT_GOAL := help
.PHONY: help lint lint-fix index toc toc-check new-note new-lab list-modules check-links check-paths check clean

help: ## Show this help
	@echo "Mastering Embedded Systems Engineering - available targets:"
	@echo
	@grep -hE '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'
	@echo

lint: ## Run markdownlint over all Markdown notes
	@echo ">> linting Markdown files"
	@$(MARKDOWNLINT) "**/*.md" \
		--ignore node_modules \
		--ignore .git

lint-fix: ## Apply markdownlint auto-fixes where possible
	@echo ">> auto-fixing Markdown files"
	@$(MARKDOWNLINT) "**/*.md" \
		--ignore node_modules \
		--ignore .git \
		--fix

index: ## Regenerate docs/INDEX.md (course map + note listing)
	@echo ">> generating $(INDEX_FILE)"
	@mkdir -p $(dir $(INDEX_FILE))
	@./scripts/gen-index.sh > $(INDEX_FILE)
	@echo ">> wrote $(INDEX_FILE)"

toc: ## Regenerate the table of contents of every note
	@echo ">> regenerating table of contents"
	@./scripts/gen-toc.py

toc-check: ## Verify that every table of contents is up to date
	@./scripts/gen-toc.py --check

new-note: ## Create a new note: make new-note MODULE=05-yocto TITLE="..."
	@if [ -z "$(MODULE)" ] || [ -z "$(TITLE)" ]; then \
		echo "error: usage: make new-note MODULE=<module-dir> TITLE=\"<title>\""; \
		exit 1; \
	fi
	@./scripts/new-note.sh "$(MODULE)" "$(TITLE)"
	@./scripts/gen-toc.py "$(MODULE_DIR)/$(MODULE)"

new-lab: ## Create a new lab: make new-lab MODULE=05 TITLE="..."
	@if [ -z "$(MODULE)" ] || [ -z "$(TITLE)" ]; then \
		echo "error: usage: make new-lab MODULE=<module-number> TITLE=\"<title>\""; \
		exit 1; \
	fi
	@./scripts/new-lab.sh "$(MODULE)" "$(TITLE)"

list-modules: ## List modules and their note counts
	@for d in $(MODULE_DIR)/*/; do \
		[ -d "$$d" ] || continue; \
		n=$$(find "$$d" -maxdepth 1 -name '*.md' ! -name 'README.md' | wc -l); \
		printf "  %-28s %s note(s)\n" "$$(basename "$$d")" "$$n"; \
	done

check-links: ## Verify that all relative Markdown links resolve
	@./scripts/check-links.sh

check-paths: ## Verify that no hardcoded user home directories are present
	@./scripts/check-paths.sh

check: lint check-links check-paths toc-check ## Run all checks (lint + link + path + TOC validation)

clean: ## Remove generated artifacts
	@echo ">> cleaning generated files"
	@rm -f $(INDEX_FILE)
	@find . -name '.DS_Store' -delete 2>/dev/null || true
	@echo ">> done"

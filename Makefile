.PHONY: fmt fmt-check validate test lint-ansible help

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

fmt: ## Format all Terraform files recursively
	terraform fmt -recursive terraform/

fmt-check: ## Verify Terraform formatting without modifying files
	terraform fmt -check -recursive -diff terraform/

validate: ## Validate all Terraform modules and environments (no backend required)
	@for dir in terraform/modules/* terraform/environments/*; do \
		echo "==> Validating $$dir"; \
		(cd "$$dir" && terraform init -backend=false -input=false >/dev/null && terraform validate); \
	done

lint-ansible: ## Run ansible-lint across playbooks and roles
	cd ansible && ansible-lint playbooks/ roles/

test: ## Run automated IaC policy and structure guardrail tests
	python3 -m unittest discover -s tests -v

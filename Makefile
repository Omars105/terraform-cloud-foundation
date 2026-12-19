ENV ?= dev
TF_DIR := infrastructure/environments/$(ENV)

.PHONY: help fmt validate plan apply deploy verify cleanup test-tf ansible-check

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}'

fmt: ## Format all Terraform files recursively
	terraform fmt -recursive

fmt-check: ## Check Terraform formatting
	terraform fmt -check -recursive

validate: ## Validate Terraform configuration for ENV
	terraform -chdir=$(TF_DIR) init -backend=false
	terraform -chdir=$(TF_DIR) validate

plan: ## Run Terraform plan for ENV
	terraform -chdir=$(TF_DIR) init -backend-config=backend.hcl
	terraform -chdir=$(TF_DIR) plan

apply: ## Run Terraform apply for ENV
	terraform -chdir=$(TF_DIR) init -backend-config=backend.hcl
	terraform -chdir=$(TF_DIR) apply

deploy: ## Deploy infrastructure and application for ENV
	./scripts/deploy.sh $(ENV)

verify: ## Verify deployed infrastructure and application for ENV
	./scripts/verify.sh $(ENV)

cleanup: ## Destroy infrastructure for ENV
	./scripts/cleanup.sh $(ENV)

test-tf: ## Run Terraform native tests
	terraform -chdir=tests/terraform init -backend=false
	terraform -chdir=tests/terraform test

ansible-check: ## Syntax-check Ansible playbook
	ansible-playbook -i ansible/inventory/hosts.example.ini ansible/playbooks/configure-server.yml --syntax-check

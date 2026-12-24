ENV ?= dev
TF_DIR := infrastructure/environments/$(ENV)

.PHONY: help fmt fmt-check validate plan apply deploy verify cleanup test-tf ansible-check

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}'

fmt: ## Format all Terraform files recursively
	terraform fmt -recursive

fmt-check: ## Check Terraform formatting without modifying files
	terraform fmt -check -recursive

validate: ## Validate Terraform configuration for ENV
	terraform -chdir=$(TF_DIR) init -backend=false
	terraform -chdir=$(TF_DIR) validate

test-tf: ## Run offline Terraform native tests
	terraform -chdir=tests/terraform init -backend=false
	terraform -chdir=tests/terraform test

plan: ## Run Terraform plan for ENV
	terraform -chdir=$(TF_DIR) init -backend-config=backend.hcl
	terraform -chdir=$(TF_DIR) plan

apply: ## Run Terraform apply for ENV
	terraform -chdir=$(TF_DIR) init -backend-config=backend.hcl
	terraform -chdir=$(TF_DIR) apply

deploy: ## Deploy infrastructure for ENV via script
	./scripts/deploy.sh $(ENV)

verify: ## Verify formatting, validation, and live HTTP endpoint for ENV
	./scripts/verify.sh $(ENV)

cleanup: ## Destroy infrastructure for ENV to stay within AWS Free Tier
	./scripts/cleanup.sh $(ENV)

ansible-check: ## Syntax-check Ansible playbook
	ansible-playbook -i ansible/inventory/hosts.example.ini ansible/playbooks/configure-server.yml --syntax-check

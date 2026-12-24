# Terraform Cloud Foundation

A modular Infrastructure as Code (IaC) foundation on AWS built with **Terraform**, **Ansible**, **Docker**, and **GitHub Actions** — configured for **AWS Free Tier** in `eu-north-1` (Stockholm).

## Architecture Overview

- **Remote State Bootstrap (`bootstrap/state-backend/`)**: S3 bucket (versioned, `AES256`-encrypted, public access blocked) and DynamoDB table (`PAY_PER_REQUEST`, `LockID`) for Terraform state locking.
- **Modular Terraform (`infrastructure/modules/`)**:
  - `networking` — VPC, public/private subnets, Internet Gateway, route tables (NAT Gateway disabled by default for Free Tier).
  - `security` — Security Group with HTTP (80), optional HTTPS (443), and IP-restricted SSH (22).
  - `iam` — EC2 IAM role with SSM Session Manager access and least-privilege S3 bucket policy.
  - `storage` — S3 bucket with versioning, `AES256` encryption, and 30-day noncurrent version expiration.
  - `compute` — Ubuntu 24.04 LTS `t3.micro` EC2 instance (Free Tier eligible in `eu-north-1`) with IMDSv2 enforced and encrypted 20 GB `gp3` volume.
- **Environment Composition (`infrastructure/environments/dev/`)**: Wires all 5 modules together using partial S3 backend config (`backend.hcl`).
- **Configuration Management (`ansible/`)**: Installs Docker and deploys the containerized Nginx app (`app/demo-app/`) idempotently with `--restart unless-stopped`.
- **Automation & CI/CD**: `Makefile` shortcuts, `scripts/` (`deploy.sh`, `verify.sh`, `cleanup.sh`), offline `terraform test` (`mock_provider "aws" {}`), integration smoke test, and GitHub Actions workflows.

## Repository Structure

```text
terraform-cloud-foundation/
├── bootstrap/state-backend/       # Day-0 S3 + DynamoDB remote state bootstrap
├── infrastructure/
│   ├── modules/                   # Reusable Terraform modules
│   │   ├── networking/
│   │   ├── security/
│   │   ├── iam/
│   │   ├── compute/
│   │   └── storage/
│   └── environments/dev/          # Dev environment composition (eu-north-1)
├── ansible/                       # Server configuration & app deployment
├── app/demo-app/                  # Containerized Nginx demo application
├── scripts/                       # deploy.sh, verify.sh, cleanup.sh
├── tests/                         # Terraform native tests & HTTP smoke test
├── docs/                          # Architecture, ADRs, security, cost, runbooks
├── .github/workflows/             # GitHub Actions CI/CD workflows
└── Makefile                       # Common command shortcuts
```

## Quick Start

### 1. Generate SSH Key Pair (Local Only)
```bash
ssh-keygen -t ed25519 -f ~/.ssh/terraform-cloud-foundation -C "dev-ansible"
```

### 2. Bootstrap Remote State (Run Once)
```bash
cd bootstrap/state-backend
terraform init
terraform apply
```
Save the `state_bucket_name` and `lock_table_name` outputs.

### 3. Configure `dev` Environment
```bash
cd ../../infrastructure/environments/dev
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars
```
- Update `backend.hcl` with your `state_bucket_name` and `lock_table_name`.
- Update `terraform.tfvars` with your public IP (`/32`) in `allowed_ssh_cidrs` and your `.pub` key path.

### 4. Validate, Test, and Deploy (from Repo Root)
```bash
make fmt-check
make validate
make test-tf
make deploy
```

### 5. Configure EC2 & Deploy `demo-app` with Ansible
```bash
cp ansible/inventory/hosts.example.ini ansible/inventory/hosts.ini
# Replace the placeholder IP with: terraform -chdir=infrastructure/environments/dev output -raw instance_public_ip
cd ansible
ansible-playbook -i inventory/hosts.ini playbooks/configure-server.yml
```

### 6. Verify & Clean Up
```bash
cd ..
make verify
./tests/integration/smoke_test.sh http://<EC2_PUBLIC_IP>

# Always tear down dev when finished to stay within AWS Free Tier
make cleanup
```

## GitHub Actions Authentication Note

> **Best Practice Notice:** In production, **AWS OIDC (`id-token: write` + `AWS_ROLE_ARN`)** is the recommended best practice for authenticating GitHub Actions to AWS because it issues short-lived temporary credentials with zero stored static keys.
>
> Because this project runs on an **AWS Free Tier account** where enabling IAM Identity Providers/advanced features would require upgrading the account and removing spend limits, `terraform-plan.yml` and `terraform-apply.yml` use **IAM access keys** stored as GitHub Secrets for testing purposes:
> - `AWS_ACCESS_KEY_ID`
> - `AWS_SECRET_ACCESS_KEY`
> - `TF_STATE_BUCKET`
> - `TF_LOCK_TABLE`
>
> Rotate and delete IAM access keys once you finish testing.

## AWS Free Tier Choices

- **Region**: `eu-north-1` (`t3.micro` is Free Tier eligible here).
- **No NAT Gateway** by default (`enable_nat_gateway = false`, avoiding ~\$32/month).
- **SSE-S3 (`AES256`)** instead of KMS CMKs (avoiding \$1/key/month).
- **20 GB `gp3` EBS** root volume (within the 30 GB Free Tier limit).

## License

MIT — see [LICENSE](LICENSE).

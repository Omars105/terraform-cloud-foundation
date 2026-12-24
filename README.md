# Terraform Cloud Foundation

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6.0-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-eu--north--1%20(Free%20Tier)-FF9900?logo=amazonwebservices&logoColor=white)](https://aws.amazon.com/free/)
[![Ansible](https://img.shields.io/badge/Ansible-Configuration-EE0000?logo=ansible&logoColor=white)](https://www.ansible.com/)
[![Docker](https://img.shields.io/badge/Docker-Nginx%20Alpine-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A production-oriented, modular Infrastructure as Code (IaC) foundation on AWS built with **Terraform**, **Ansible**, **Docker**, and **GitHub Actions** — engineered to stay within the **AWS Free Tier** in `eu-north-1` (Stockholm).

---

## Architecture Diagram

![Terraform Cloud Foundation Architecture Diagram](docs/screenshots/architecture-diagram.jpg)

---

## How the Project Works (Simple View)

### 1. End-to-End Lifecycle

```mermaid
flowchart LR
    A["1. Bootstrap\nS3 + DynamoDB"] --> B["2. Terraform\nVPC, SG, IAM, S3, EC2"]
    B --> C["3. Ansible\nInstall Docker via SSH"]
    C --> D["4. Docker\nRun Nginx demo-app"]
    D --> E["5. Verify\nHTTP 200 Smoke Test"]
    E --> F["6. Cleanup\nDestroy Dev ($0)"]
```

### 2. GitHub Actions CI/CD Pipeline

```mermaid
flowchart TD
    PR["Push / Pull Request to main"] --> Checks["terraform-checks.yml\nfmt • validate • test"]
    PR -->|"touches infrastructure/**"| Plan["terraform-plan.yml\nPreview AWS Changes"]
    Manual["Manual Trigger\n(workflow_dispatch)"] --> Apply["terraform-apply.yml\nDeploy dev Environment"]
```

---

## Foundation Modules (Built in Dependency Order)

| Order | Module | What It Provisions | Key Security & Free-Tier Choice |
| :--- | :--- | :--- | :--- |
| 1 | `networking` | VPC (`10.0.0.0/16`), public & private subnets, IGW, route tables | NAT Gateway disabled by default (saves ~\$32/mo) |
| 2 | `security` | Security group with standalone v5 ingress/egress rules | SSH (22) closed by default; restricted to `YOUR_IP/32` |
| 3 | `storage` | Private S3 bucket for app/artifacts | `AES256` (no KMS CMK fee), TLS-only policy, 30-day lifecycle |
| 4 | `iam` | EC2 IAM role + instance profile | SSM Session Manager + S3 access scoped to 1 bucket ARN |
| 5 | `compute` | Ubuntu 24.04 LTS EC2 instance (`t3.micro`) | Free Tier in `eu-north-1`, IMDSv2 enforced, 20 GB encrypted `gp3` |

---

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
├── ansible/                       # Server configuration & Docker deployment
├── app/demo-app/                  # Containerized Nginx demo application
├── scripts/                       # deploy.sh, verify.sh, cleanup.sh
├── tests/                         # Offline Terraform tests & HTTP smoke test
├── docs/                          # Architecture, ADRs, security, cost, runbooks
├── .github/workflows/             # GitHub Actions CI/CD workflows
└── Makefile                       # Common command shortcuts
```

---

## Quick Start

### 1. Generate SSH Key Pair (Local Only)
```bash
ssh-keygen -t ed25519 -f ~/.ssh/terraform-cloud-foundation -C "dev-ansible"
```
Only the **public key** (`.pub`) is uploaded to AWS via Terraform; your **private key** stays on your machine for Ansible.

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
- Update `backend.hcl` with `state_bucket_name` and `lock_table_name`.
- Update `terraform.tfvars` with your public IP (`/32`) in `allowed_ssh_cidrs` and your `.pub` key path.

### 4. Validate, Test & Deploy (from Repo Root)
```bash
make fmt-check
make validate
make test-tf
make deploy
```

### 5. Configure EC2 & Deploy `demo-app` with Ansible
```bash
cp ansible/inventory/hosts.example.ini ansible/inventory/hosts.ini
# Replace the placeholder IP with:
# terraform -chdir=infrastructure/environments/dev output -raw instance_public_ip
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

---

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

---

## AWS Free Tier Choices

| Setting | Choice | Why |
| :--- | :--- | :--- |
| Region | `eu-north-1` | `t3.micro` is Free Tier eligible here |
| NAT Gateway | `enable_nat_gateway = false` | Avoids ~\$32/month charge |
| Encryption | SSE-S3 (`AES256`) | Avoids \$1/key/month KMS CMK charge |
| EBS Root Volume | 20 GB `gp3` (encrypted) | Fits within the 30 GB Free Tier limit |
| Remote State Lock | DynamoDB `PAY_PER_REQUEST` | \$0 when idle |

---

## Documentation

- [Architecture Overview](docs/architecture/overview.md)
- [ADR-0001: Remote State Backend](docs/adr/0001-remote-state-backend.md)
- [Security Baseline](docs/security/security-baseline.md)
- [Cost Estimation (Free Tier)](docs/cost/cost-estimation.md)
- [Troubleshooting Guide](docs/troubleshooting/common-issues.md)
- [Screenshots Checklist](docs/screenshots/README.md)

---

## Live Deployment Showcase

### Live Application (`demo-app` on Nginx + Docker)
![Live Demo App](docs/screenshots/demo-app-live.png)

### AWS EC2 Instance (`t3.micro` in `eu-north-1a`, 3/3 checks passed)
![AWS EC2 Console](docs/screenshots/aws-ec2-console.png)

### DynamoDB State Lock Table (`LockID`)
![AWS DynamoDB Lock Table](docs/screenshots/aws-dynamodb-locks.png)

### Ansible Configuration & Deployment (`ok=10, changed=7, failed=0`)
![Ansible Playbook Run](docs/screenshots/ansible-playbook-run.png)

### Verification & HTTP 200 Smoke Test
![Verify and Smoke Test](docs/screenshots/verify-smoke-test.png)

### Clean Teardown (`28 resources destroyed`)
![Terraform Destroy Cleanup](docs/screenshots/terraform-destroy-cleanup.png)

## License

MIT — see [LICENSE](LICENSE).

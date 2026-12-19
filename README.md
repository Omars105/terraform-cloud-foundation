# Terraform Cloud Foundation

A production-oriented Infrastructure as Code (IaC) foundation built with **Terraform**, **Ansible**, **Docker**, and **GitHub Actions** on AWS.

## Overview

This repository provisions a modular, multi-tier cloud foundation on AWS, configures compute instances with Ansible, and deploys a containerized demo web application.

### Key Capabilities

- **Remote State Bootstrap**: S3 bucket (versioned, encrypted, public-access blocked) and DynamoDB table for state locking.
- **Modular Terraform Architecture**: Reusable modules for `networking`, `security`, `iam`, `compute`, and `storage`.
- **Environment Isolation**: Clean separation of environment configuration under `infrastructure/environments/dev`.
- **Configuration Management**: Ansible playbook and roles (`docker`, `application`) to harden hosts and run the containerized app.
- **Automation & CI/CD**: Helper scripts (`deploy.sh`, `verify.sh`, `cleanup.sh`), `Makefile` targets, and GitHub Actions workflows for checks, plan, and apply.

## Repository Structure

```text
terraform-cloud-foundation/
├── bootstrap/state-backend/       # S3 + DynamoDB remote state bootstrap
├── infrastructure/
│   ├── modules/                   # Reusable Terraform modules
│   │   ├── networking/
│   │   ├── security/
│   │   ├── iam/
│   │   ├── compute/
│   │   └── storage/
│   └── environments/dev/          # Dev environment composition
├── ansible/                       # Server configuration & app deployment
├── app/demo-app/                  # Containerized Nginx demo application
├── scripts/                       # Deploy, verify, and cleanup scripts
├── tests/                         # Terraform and integration tests
├── docs/                          # Architecture, ADRs, security, cost, runbooks
└── .github/workflows/             # CI/CD pipelines
```

## Quick Start

1. **Bootstrap Remote State**
   ```bash
   cd bootstrap/state-backend
   terraform init
   terraform apply
   ```

2. **Configure Dev Environment**
   ```bash
   cd ../../infrastructure/environments/dev
   cp terraform.tfvars.example terraform.tfvars
   cp backend.hcl.example backend.hcl
   ```
   Update `backend.hcl` with the bucket and DynamoDB table created in step 1.

3. **Deploy Infrastructure & Application**
   ```bash
   make deploy ENV=dev
   ```

4. **Verify Deployment**
   ```bash
   make verify ENV=dev
   ```

5. **Clean Up**
   ```bash
   make cleanup ENV=dev
   ```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.6.0
- [AWS CLI](https://aws.amazon.com/cli/) v2 configured with appropriate credentials
- [Ansible](https://docs.ansible.com/) >= 2.15 (for server configuration)
- [Docker](https://www.docker.com/) (for local container builds/testing)

## Documentation

- [Architecture Overview](docs/architecture/overview.md)
- [Architecture Decision Records](docs/adr/0001-remote-state-backend.md)
- [Security Baseline](docs/security/security-baseline.md)
- [Cost Estimation](docs/cost/cost-estimation.md)
- [Troubleshooting Guide](docs/troubleshooting/common-issues.md)

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

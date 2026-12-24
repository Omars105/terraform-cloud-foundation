# Architecture Overview

This project implements a modular, multi-tier AWS cloud foundation provisioned with **Terraform**, configured with **Ansible**, containerized with **Docker**, and automated via **GitHub Actions** — designed to stay within the **AWS Free Tier** in `eu-north-1` (Stockholm).

## High-Level Architecture

```mermaid
flowchart TB
    subgraph Dev["Engineer Workstation / GitHub Actions"]
        TF["Terraform CLI"]
        ANS["Ansible (SSH)"]
        GHA["GitHub Actions CI/CD"]
    end

    subgraph State["Day-0 Remote State (bootstrap/state-backend)"]
        S3State["S3 Bucket (AES256 + Versioning)"]
        DDB["DynamoDB Table (LockID)"]
    end

    subgraph AWS["AWS Region: eu-north-1"]
        subgraph VPC["VPC (10.0.0.0/16)"]
            IGW["Internet Gateway"]
            subgraph PubSub["Public Subnets (eu-north-1a / 1b)"]
                EC2["EC2 t3.micro (Ubuntu 24.04)\nIMDSv2 + Docker + Nginx"]
                SG["Security Group\nHTTP 80 | SSH from YOUR_IP/32"]
            end
            subgraph PrivSub["Private Subnets (eu-north-1a / 1b)"]
                PrivNote["Reserved for future DB/internal tier\n(NAT Gateway disabled for Free Tier)"]
            end
        end
        S3App["S3 Storage Bucket\n(AES256 + 30d lifecycle)"]
        IAM["IAM Role + Instance Profile\n(SSM + Scoped S3 Access)"]
    end

    TF --> S3State
    TF --> DDB
    GHA --> TF
    TF --> VPC
    TF --> S3App
    TF --> IAM
    ANS -->|"SSH (ed25519 key)"| EC2
    IGW --- EC2
    SG --- EC2
    IAM --- EC2
    EC2 -->|"Temporary STS creds"| S3App
```

## Module Dependency Order

| Order | Module | Responsibility | Consumes | Exposes |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `networking` | VPC, public/private subnets, IGW, route tables, optional NAT toggle | Variables only | `vpc_id`, `public_subnet_ids`, `private_subnet_ids` |
| 2 | `security` | Security group with standalone v5 ingress/egress rules | `vpc_id` | `app_security_group_id` |
| 3 | `storage` | Encrypted, versioned S3 bucket with 30-day noncurrent expiration | Variables only | `bucket_name`, `bucket_arn` |
| 4 | `iam` | EC2 IAM role, SSM policy, least-privilege S3 policy, instance profile | `bucket_arn` | `instance_profile_name`, `iam_role_arn` |
| 5 | `compute` | Dynamic Ubuntu 24.04 AMI, `t3.micro`, IMDSv2, encrypted 20 GB `gp3`, optional SSH key pair | `subnet_id`, `security_group_id`, `iam_instance_profile_name` | `instance_id`, `instance_public_ip` |

## End-to-End Delivery Flow

1. **Bootstrap (Day 0):** `bootstrap/state-backend/` creates the S3 state bucket and DynamoDB lock table using local state (run once).
2. **Provision (Terraform):** `infrastructure/environments/dev/` composes all 5 modules using partial S3 backend config (`backend.hcl` locally, GitHub Secrets in CI).
3. **Configure & Deploy (Ansible + Docker):** `ansible/playbooks/configure-server.yml` installs Docker Engine, copies `app/demo-app/`, builds `demo-app:latest`, and runs the container idempotently on port `80`.
4. **Verify:** `scripts/verify.sh` and `tests/integration/smoke_test.sh` confirm Terraform validity and HTTP `200` on the live EC2 public IP.
5. **Teardown:** `scripts/cleanup.sh` (`make cleanup`) destroys `dev` resources to keep Free Tier usage at \$0.

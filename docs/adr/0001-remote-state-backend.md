# ADR-0001: Use S3 + DynamoDB for Terraform Remote State

- **Status:** Accepted
- **Date:** 2026-12-24
- **Region:** `eu-north-1`

## Context

Terraform tracks all managed cloud resources in a state file (`terraform.tfstate`). Storing state locally on an engineer's laptop creates three major risks:

1. **No collaboration or CI/CD sharing:** GitHub Actions runners cannot see a local state file.
2. **Risk of loss or corruption:** Losing `terraform.tfstate` orphans live AWS resources.
3. **Concurrent write races:** Two simultaneous `terraform apply` runs can overwrite each other's state changes.

Because `terraform.tfstate` can contain sensitive resource attributes, it must never be committed to Git.

## Decision

Provision a dedicated Day-0 bootstrap stack (`bootstrap/state-backend/`) using local state **once** to create:

- **Amazon S3 bucket** (globally unique via `data.aws_caller_identity.current.account_id`):
  - Versioning enabled for state rollback.
  - Server-side encryption enabled (`AES256` / SSE-S3 — no KMS CMK fee).
  - All four public access block settings enabled.
- **Amazon DynamoDB table** (`PAY_PER_REQUEST`, partition key `LockID` of type `S`, SSE enabled) for distributed state locking.

All environments (`infrastructure/environments/dev/`) declare an empty `backend "s3" {}` block and receive connection parameters at `init` time via `backend.hcl` (local, gitignored) or `-backend-config` flags (GitHub Actions Secrets).

## Consequences

- **Positive:** Safe team/CI collaboration, encrypted & versioned state, protection against concurrent applies, isolated blast radius (`bootstrap/` is never touched by `dev` deployments).
- **Positive:** Fits cleanly within AWS Free Tier (`PAY_PER_REQUEST` DynamoDB costs \$0 when idle; SSE-S3 avoids \$1/month KMS CMKs).
- **Trade-off:** Requires one-time manual bootstrap execution before initializing any environment.

## Alternatives Considered

- **Terraform Cloud / HCP Terraform:** Simplifies state management, but S3 + DynamoDB demonstrates native AWS IAM/storage/locking patterns.
- **Terraform 1.10+ native S3 locking (`use_lockfile = true`):** Valid modern alternative that removes DynamoDB; S3 + DynamoDB was chosen here because it remains widely deployed in enterprise AWS environments.

# ADR-0001: Remote State Backend with S3 and DynamoDB

## Status

Accepted

## Context

Multiple engineers and CI/CD pipelines need a consistent, concurrency-safe way to read and update Terraform state.

## Decision

Store Terraform state in an AWS S3 bucket with versioning and server-side encryption enabled, and use an AWS DynamoDB table (`PAY_PER_REQUEST`) for state locking.

## Consequences

- Prevents concurrent `terraform apply` runs from corrupting state.
- Enables state history recovery via S3 object versioning.
- Requires running `bootstrap/state-backend` once per AWS account/region before initializing environments.

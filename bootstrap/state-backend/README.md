# Remote State Backend Bootstrap

This directory provisions the foundational AWS resources required to store and lock Terraform state remotely:

- **S3 Bucket**: Stores `.tfstate` files with versioning enabled, SSE-S3 encryption, and public access blocked.
- **DynamoDB Table**: Provides distributed state locking (`LockID` hash key) with on-demand billing.

## Usage

```bash
terraform init
terraform plan
terraform apply
```

After applying, copy the `state_bucket_name` and `lock_table_name` outputs into `infrastructure/environments/dev/backend.hcl`.

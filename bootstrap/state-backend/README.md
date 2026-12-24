# Remote State Backend Bootstrap

Provisions the AWS S3 bucket and DynamoDB table required to store and lock Terraform remote state for all environments.

## Usage (Run Once)

```bash
cd bootstrap/state-backend
terraform init
terraform apply
```

Use the outputs (`state_bucket_name`, `lock_table_name`, `aws_region`) to populate `infrastructure/environments/dev/backend.hcl`.

# Troubleshooting Common Issues

## 1. `terraform init` fails with missing backend configuration
Ensure `backend.hcl` exists in `infrastructure/environments/dev/` (copy from `backend.hcl.example`) and matches the S3 bucket and DynamoDB table created by `bootstrap/state-backend`.

## 2. State lock error (`Error acquiring the state lock`)
If a previous run crashed and left a stale lock, verify no other apply is running, then run:
```bash
terraform force-unlock <LOCK_ID>
```

## 3. Cannot connect to EC2 via SSH
By default, `ssh_ingress_cidrs` is `[]` and AWS Systems Manager (SSM) Session Manager is enabled. Either connect via SSM or set `ssh_ingress_cidrs = ["YOUR_IP/32"]` in `terraform.tfvars`.

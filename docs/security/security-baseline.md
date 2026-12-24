# Security Baseline

Security controls implemented across Terraform, Ansible, and GitHub Actions in this repository.

## Infrastructure Controls

| Area | Control | Implementation |
| :--- | :--- | :--- |
| **State Storage** | Encrypted at rest, versioned, no public access | `aws_s3_bucket_*` resources in `bootstrap/state-backend/main.tf` (`AES256`, versioning `Enabled`, all 4 public-access-block flags `true`) |
| **Secrets Hygiene** | Prevent committing state, keys, or env vars | `.gitignore` blocks `*.tfstate`, `*.tfvars`, `backend.hcl`, `*.pem`, `*.key`, `hosts.ini`, `.env` |
| **Network Exposure** | Restrict SSH to operator IP only | `security` module uses `for_each = toset(var.allowed_ssh_cidrs)` — defaults to `[]` (closed) |
| **IAM Least Privilege** | No static AWS keys on EC2 | `iam` module attaches an instance profile with `AmazonSSMManagedInstanceCore` and S3 access scoped to the single `storage` bucket ARN |
| **Instance Metadata** | Mitigate SSRF credential theft | `compute` module enforces **IMDSv2** (`http_tokens = "required"`, `http_put_response_hop_limit = 1`) |
| **Disk Encryption** | Encrypted EBS root volume | `root_block_device { encrypted = true }` on `aws_instance.app` |
| **SSH Key Management** | Private key never enters Terraform state | Local `ssh-keygen -t ed25519`; only the `.pub` file is uploaded to `aws_key_pair` |
| **Storage Bucket** | Private, encrypted, lifecycle-managed | Public access blocked, `AES256`, 30-day noncurrent version expiration |

## CI/CD Authentication Note (Free Tier Trade-Off)

- **Recommended Production Standard:** GitHub Actions **OIDC** (`permissions: id-token: write` + `aws-actions/configure-aws-credentials@v4` with `role-to-assume: ${{ secrets.AWS_ROLE_ARN }}`) eliminates long-lived AWS credentials.
- **Current Lab Configuration:** This project runs on an **AWS Free Tier** account where activating IAM Identity Providers/advanced features would remove account spend limits. Therefore, `terraform-plan.yml` and `terraform-apply.yml` temporarily authenticate via IAM access keys stored in GitHub Secrets (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`).
- **Mitigation:** Rotate and delete IAM access keys immediately after testing, and never commit credentials to the repository.

## Pre-Production Hardening Checklist

- [ ] Enable `lifecycle { prevent_destroy = true }` on the state S3 bucket and DynamoDB table.
- [ ] Switch GitHub Actions workflows from static IAM access keys to OIDC federation.
- [ ] Enable HTTPS (`enable_https = true`) behind an ALB or reverse proxy with ACM TLS certificates.
- [ ] Remove SSH ingress (`allowed_ssh_cidrs = []`) and manage hosts exclusively through AWS SSM Session Manager.
- [ ] Add `tflint` and `trivy` / `checkov` scans to `.github/workflows/terraform-checks.yml`.

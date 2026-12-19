# Security Baseline

- **State Encryption & Isolation**: S3 state and artifacts buckets enforce SSE-S3 (`AES256`) and block all public access.
- **IMDSv2 Enforced**: EC2 instances require session-oriented IMDSv2 tokens (`http_tokens = "required"`).
- **Encrypted EBS Volumes**: Root volumes use encrypted `gp3` storage.
- **Least-Privilege IAM**: EC2 instances use SSM Session Manager (`AmazonSSMManagedInstanceCore`) instead of open SSH by default (`ssh_ingress_cidrs = []`).
- **No Secrets in Git**: `.gitignore` excludes `*.tfvars`, `backend.hcl`, `*.pem`, `*.key`, and `.env` files.

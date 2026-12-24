# Cost Estimation (AWS Free Tier — `eu-north-1`)

All defaults in this repository are tuned to keep monthly spend at **\$0.00** under the AWS Free Tier.

## Resource Breakdown

| Resource | Configuration | Est. Monthly Cost (Free Tier) | Post-Free-Tier Note |
| :--- | :--- | :--- | :--- |
| **EC2 (`compute`)** | 1 × `t3.micro` (Ubuntu 24.04) | **\$0.00** (750 hrs/mo eligible in `eu-north-1`) | ~\$8–\$9/mo if left running 24/7 |
| **EBS (`compute`)** | 20 GB `gp3`, encrypted | **\$0.00** (within 30 GB Free Tier) | ~\$1.60/mo |
| **VPC / IGW / Subnets / SG** | Default VPC resources | **\$0.00** | Always free |
| **NAT Gateway (`networking`)** | **Disabled** (`enable_nat_gateway = false`) | **\$0.00** | Enabling costs **~\$32+/mo** |
| **S3 (`state-backend` + `storage`)** | Standard, `AES256`, 30-day lifecycle | **\$0.00** (within 5 GB Free Tier) | Pennies for KB/MB state files |
| **DynamoDB (`state-backend`)** | `PAY_PER_REQUEST` | **\$0.00** (minimal lock reads/writes) | Negligible |
| **KMS** | **Not used** (`AES256` SSE-S3 instead) | **\$0.00** | CMKs cost \$1/key/month |
| **GitHub Actions** | Public repo / Free tier minutes | **\$0.00** | — |
| **Total (Dev Lab)** | | **\$0.00 / mo** | |

## Cost Safety Habits

1. **Always tear down `dev` after practicing:**
   ```bash
   make cleanup
   ```
2. **Never enable NAT Gateway in `dev`** unless explicitly testing private-subnet egress.
3. **Avoid leaving unattached Elastic IPs** after destroying resources (`cleanup.sh` removes all Terraform-managed resources).
4. **Verify with offline tests first:** Run `make test-tf` (`mock_provider "aws" {}`) before provisioning real AWS resources.

# Cost Estimation (Dev Environment)

Approximate monthly AWS cost in `us-east-1` (on-demand pricing, subject to AWS free tier):

| Resource | Configuration | Est. Monthly Cost |
| :--- | :--- | :--- |
| EC2 Instance | 1x `t3.micro` (730 hrs) | ~$7.59 |
| EBS Root Volume | 20 GiB `gp3` | ~$1.60 |
| S3 State & Artifacts | < 1 GB storage | < $0.10 |
| DynamoDB Lock Table | On-demand, minimal ops | < $0.10 |
| VPC / Subnets / IGW | No NAT Gateway in dev | $0.00 |

**Total Estimated Dev Cost**: **~$9.40 / month** (lower if eligible for AWS Free Tier).

# Screenshots

Store deployment proof screenshots here to showcase the working end-to-end project in your portfolio README.

## Recommended Captures

1. `terraform-checks-pass.png` — Green GitHub Actions `Terraform Checks` workflow (`fmt`, `validate`, `test`).
2. `terraform-plan-apply.png` — Output of `terraform apply` showing the `eu-north-1` resources created cleanly.
3. `aws-vpc-ec2-console.png` — AWS Console showing the VPC, public/private subnets, and running `t3.micro` EC2 instance.
4. `ansible-playbook-run.png` — Successful `ansible-playbook` run deploying `docker` and `demo-app`.
5. `demo-app-live.png` — Browser showing the live `Terraform Cloud Foundation` Nginx page at `http://<EC2_PUBLIC_IP>/`.
6. `terraform-destroy-cleanup.png` — Output of `make cleanup` confirming resources were destroyed cleanly.

> **Security reminder:** Blur or crop your real AWS Account ID and personal public IP before committing screenshots to a public repository.

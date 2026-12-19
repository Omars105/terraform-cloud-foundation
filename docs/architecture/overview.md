# Architecture Overview

## Components

1. **Bootstrap (`bootstrap/state-backend`)**: Creates an encrypted, versioned S3 bucket and a DynamoDB lock table for Terraform remote state.
2. **Networking (`infrastructure/modules/networking`)**: Provisions a VPC with public and private subnets across multiple Availability Zones, an Internet Gateway, and route tables.
3. **Security (`infrastructure/modules/security`)**: Defines least-privilege security groups for web traffic (80/443) and optional SSH access.
4. **IAM (`infrastructure/modules/iam`)**: Creates an EC2 instance role and instance profile with `AmazonSSMManagedInstanceCore` and scoped S3 read permissions.
5. **Compute (`infrastructure/modules/compute`)**: Launches an Ubuntu 24.04 EC2 instance with IMDSv2 enforced and an encrypted GP3 root volume.
6. **Storage (`infrastructure/modules/storage`)**: Provisions a private, encrypted S3 artifacts bucket.
7. **Configuration & App (`ansible/`, `app/demo-app/`)**: Installs Docker on the host and runs the containerized Nginx demo application.

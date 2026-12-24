# Offline Terraform native test for the networking module
mock_provider "aws" {}

run "validate_networking_free_tier_defaults" {
  command = plan

  module {
    source = "../../infrastructure/modules/networking"
  }

  variables {
    name_prefix          = "test-dev"
    vpc_cidr             = "10.20.0.0/16"
    availability_zones   = ["eu-north-1a", "eu-north-1b"]
    public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
    private_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
  }

  assert {
    condition     = aws_vpc.this.cidr_block == "10.20.0.0/16"
    error_message = "VPC CIDR block did not match expected input."
  }

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "Expected 2 public subnets."
  }

  assert {
    condition     = length(aws_subnet.private) == 2
    error_message = "Expected 2 private subnets."
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "NAT Gateway must stay disabled by default on AWS Free Tier."
  }
}

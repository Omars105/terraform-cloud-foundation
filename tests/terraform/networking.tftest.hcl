# Terraform native test for the networking module
mock_provider "aws" {}

run "validate_networking_inputs" {
  command = plan

  module {
    source = "../../infrastructure/modules/networking"
  }

  variables {
    name_prefix          = "test-dev"
    vpc_cidr             = "10.20.0.0/16"
    availability_zones   = ["us-east-1a", "us-east-1b"]
    public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
    private_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
  }

  assert {
    condition     = aws_vpc.this.cidr_block == "10.20.0.0/16"
    error_message = "VPC CIDR block did not match expected input."
  }
}

data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = "dataforest-terraform-state"
    key    = "vpc/terraform.tfstate"
    region = var.aws_region
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

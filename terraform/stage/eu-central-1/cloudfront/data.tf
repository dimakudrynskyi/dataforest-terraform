data "terraform_remote_state" "ec2" {
  backend = "s3"

  config = {
    bucket = "dataforest-terraform-state"
    key    = "ec2/terraform.tfstate"
    region = var.aws_region
  }
}

terraform {
  backend "s3" {
    bucket = "cim-b-terraform-state"
    key    = "vpc/terraform.tfstate"
    region = "us-east-1"
  }
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "default"
}

# -----------------------------------------------------------
# VPC and Subnet
# -----------------------------------------------------------
resource "aws_vpc" "g1resource" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "CIM-B-VPC"
  }
}

resource "aws_subnet" "grp2" {
  vpc_id     = aws_vpc.g1resource.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "CIM-B-subnet"
  }
}

# Security Group 
resource "aws_security_group" "sg" {
  name        = "CIM-B-SG"
  description = "Security Group for Terraform Challenge"
  vpc_id      = aws_vpc.g1resource.id

  tags = {
    Name = "CIM-B-SG"
  }
}
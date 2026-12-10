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
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "ubuntu" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.grp2.id
  vpc_security_group_ids      = [aws_security_group.sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "G6-ec2-ubuntu"
  }
}

output "ec2_public_ip" {
  value = aws_instance.ubuntu.public_ip
}

# -----------------------------------------------------------
# Internet Gateway
# -----------------------------------------------------------
resource "aws_internet_gateway" "g3igw" {
  vpc_id = aws_vpc.g1resource.id

  tags = {
    Name = "CIM-B-IGW"
  }
}

# -----------------------------------------------------------
# Route Table + route par défaut + association subnet
# -----------------------------------------------------------
resource "aws_route_table" "g4rt" {
  vpc_id = aws_vpc.g1resource.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.g3igw.id
  }

  tags = {
    Name = "CIM-B-RT"
  }
}

resource "aws_route_table_association" "g4rta" {
  subnet_id      = aws_subnet.grp2.id
  route_table_id = aws_route_table.g4rt.id
}

# -----------------------------------------------------------
# Outputs
# -----------------------------------------------------------
output "igw_id" {
  description = "ID de l'Internet Gateway"
  value       = aws_internet_gateway.g3igw.id
}

output "route_table_id" {
  description = "ID de la Route Table"
  value       = aws_route_table.g4rt.id
}

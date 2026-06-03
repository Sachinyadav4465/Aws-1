terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# AWS Region (N. Virginia)
provider "aws" {
  region = "us-east-1" 
}

# AUTOMATION: Latest Ubuntu 22.04 LTS AMI search karne ke liye
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

# 1. Security Group (Naam badal kar 'fashion-prod-sg' kar diya hai)
resource "aws_security_group" "fashion_prod_sg" {
  name        = "fashion-prod-sg"
  description = "Allow inbound traffic for Fashion DevOps tools"

  # SSH Port
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Jenkins Port
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # React Website Port
  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Grafana / Node Port
  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound rules (Internet access)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 2. AWS EC2 Instance (Server ka tag name bhi 'Fashion-Prod-Server' kar diya hai)
# main.tf me niche scroll karke sirf ye line update karo:
resource "aws_instance" "devops_server" {
  ami                    = data.aws_ami.ubuntu.id 
  instance_type          = "t3.micro"             
  vpc_security_group_ids = [aws_security_group.fashion_prod_sg.id] 
  
  key_name               = "fashion-key" # 👈 'my-aws-key' hata kar 'fashion-key' kar diya
  
  tags = {
    Name = "Fashion-Prod-Server"
  }
}
# 3. Server ka Public IP print karne ke liye
output "server_public_ip" {
  value = aws_instance.devops_server.public_ip
}
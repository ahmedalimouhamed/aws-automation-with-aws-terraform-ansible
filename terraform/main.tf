terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

#Génération de clé SSH
resource "tls_private_key" "aws_key" {
  algorithm = "RSA"
  rsa_bits = 4096
}

#Sauvgarde de la clé privée localement
resource "local_file" "tls_private_key" {
  content = tls_private_key.aws_key.private_key_pem
  filename = "../keys/aws-key.pem"
  file_permission = "0400"
}

#upload de la clé publique vers AWS
resource "aws_key_pair" "generated_key"{
    key_name = "aws-key-${terraform.workspace}"
    public_key = tls_private_key.aws_key.public_key_openssh
}

#security Group
resource "aws_security_group" "web_sg"{
    name = "web_security_group"
    description = "Security group for web servers"

    ingress{
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress{
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress{
        from_port = 443
        to_port = 443
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress{
        from_port = 3306
        to_port = 3306
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress{
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "web-sg"
    }
}

resource "aws_instance" "web_servers" {
  count = 3
  
  ami = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name = aws_key_pair.generated_key.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "web-server-${count.index + 1}"
    Type = "web"
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp2"
  }

  user_data = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y python3
  EOF
}

#Data source pour l'AMI ubuntu
data "aws_ami" "ubuntu"{
    most_recent = true
    owners = ["099720109477"]

    filter{
        name = "name"
        values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
    }

    filter {
      name = "virtualization-type"
      values = ["hvm"]
    }
}
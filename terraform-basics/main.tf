# Terraform configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

# AWS Provider configuration
provider "aws" {
  region = "ap-south-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "day61_bucket" {
  bucket = "terraweek-aniruddha-day61-20261214-9f4c2a"

  tags = {
    Name        = "TerraWeek-Day1"
    Environment = "Learning"
    project     = "Terraform Basics"
  }
}

resource "aws_instance" "day61_ec2" {
  ami               = "ami-088eb9d59b000755d"
  instance_type     = "t2.micro"
  availability_zone = "ap-south-1a"
  tags = {
    Name        = "TerraWeek-Modified"
    Environment = "Learning"
    project     = "Terraform Basics"
  }
}
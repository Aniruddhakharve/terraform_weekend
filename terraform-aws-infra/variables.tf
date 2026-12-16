variable "region" {
  description = "AWS region for infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "project_name" {
  description = "Name of the Terraform project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "allowed_ports" {
  description = "List of allowed inbound ports"
  type        = list(number)
  default     = [22, 80, 443]
}

variable "extra_tags" {
  description = "Additional custom tags"
  type        = map(string)
  default     = {}
}

variable "ssh_cidr" {
  description = "Public IP allowed to access SSH"
  type        = string
  default     = "103.102.95.56/32"
}

variable "public_cidr" {
  description = "CIDR allowed for public internet traffic"
  type        = string
  default     = "0.0.0.0/0"
}
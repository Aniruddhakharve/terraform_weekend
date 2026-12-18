variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "ssh_cidr" {
  description = "Your public IPv4 address in CIDR notation for SSH access"
  type        = string
}
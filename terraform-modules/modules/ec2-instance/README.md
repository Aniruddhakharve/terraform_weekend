# EC2 Instance Module

## Purpose

Creates a reusable AWS EC2 instance.

## Inputs

| Variable | Type | Default | Description |
|---|---|---|---|
| ami_id | string | Required | AMI ID for the instance |
| instance_type | string | t2.micro | EC2 instance type |
| subnet_id | string | Required | Subnet ID |
| security_group_ids | list(string) | Required | Security Group IDs |
| instance_name | string | Required | EC2 Name tag |
| tags | map(string) | {} | Additional tags |

## Outputs

| Output | Description |
|---|---|
| instance_id | EC2 instance ID |
| public_ip | EC2 public IP |
| private_ip | EC2 private IP |

## Usage

```hcl
module "web_server" {
  source             = "./modules/ec2-instance"
  ami_id             = data.aws_ami.amazon_linux.id
  instance_type      = "t2.micro"
  subnet_id          = module.vpc.public_subnets[0]
  security_group_ids = [module.web_sg.sg_id]
  instance_name      = "terraweek-web"
  tags               = local.common_tags
}
```
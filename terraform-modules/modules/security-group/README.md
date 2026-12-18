# Security Group Module

## Purpose

Creates a reusable AWS Security Group with dynamically generated TCP ingress rules.

## Inputs

| Variable | Type | Default | Description |
|---|---|---|---|
| vpc_id | string | Required | VPC ID |
| sg_name | string | Required | Security Group name |
| ingress_ports | list(number) | [22, 80] | Allowed inbound TCP ports |
| tags | map(string) | {} | Additional tags |
| ssh_cidr | string | Required | IPv4 CIDR allowed for SSH |

## Outputs

| Output | Description |
|---|---|
| sg_id | Security Group ID |

## Usage

```hcl
module "web_sg" {
  source        = "./modules/security-group"
  vpc_id        = module.vpc.vpc_id
  sg_name       = "terraweek-web-sg"
  ingress_ports = [22, 80, 443]
  tags          = local.common_tags
  ssh_cidr      = var.ssh_cidr
}
```

## Security

SSH access is restricted to the supplied IPv4 CIDR.
HTTP and HTTPS ingress rules allow public IPv4 traffic.
All outbound IPv4 traffic is allowed.
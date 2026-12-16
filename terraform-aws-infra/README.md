# Day 62 – Terraform Providers, Resources and Dependencies

A hands-on Terraform lab that provisions a small AWS network, an EC2 instance, a Security Group with standalone rules, and an S3 bucket. The lab demonstrates implicit and explicit dependencies, Terraform's dependency graph, lifecycle meta-arguments, and safe cleanup.

> **Region:** Asia Pacific (Mumbai) – `ap-south-1`
> **Terraform AWS provider constraint:** `~> 5.0`
> **Provider selected during initialization:** `5.100.0`

## Architecture

```mermaid
flowchart TB
    VPC[ VPC – 10.0.0.0/16 ]
    SUB[ Public subnet – 10.0.1.0/24 ]
    IGW[ Internet Gateway ]
    RT[ Public route table – 0.0.0.0/0 → IGW ]
    ASSOC[ Route table association ]
    SG[ Security Group ]
    SSH[ SSH ingress – TCP 22 from lab public IP /32 ]
    HTTP[ HTTP ingress – TCP 80 from 0.0.0.0/0 ]
    EGRESS[ All outbound traffic ]
    EC2[ EC2 – t2.micro / Amazon Linux 2023 ]
    S3[ S3 app-logs bucket ]

    VPC --> SUB
    VPC --> IGW
    VPC --> RT
    IGW --> RT
    SUB --> ASSOC
    RT --> ASSOC
    VPC --> SG
    SG --> SSH
    SG --> HTTP
    SG --> EGRESS
    SUB --> EC2
    SG --> EC2
    EC2 -->|explicit depends_on| S3
```

The Terraform-generated DOT graph uses edges from each resource to its dependency. The Mermaid overview above is drawn in provisioning order to make the architecture easier to read.

## Resources created

| Resource | Terraform address | Purpose |
|---|---|---|
| VPC | `aws_vpc.main` | Network boundary, `10.0.0.0/16` |
| Public subnet | `aws_subnet.public` | Subnet `10.0.1.0/24`; public IPv4 assignment enabled |
| Internet Gateway | `aws_internet_gateway.igw` | Internet gateway attached to the VPC |
| Route table | `aws_route_table.public` | Default route through the Internet Gateway |
| Route association | `aws_route_table_association.public_association` | Associates the route table with the subnet |
| Security Group | `aws_security_group.main` | Instance-level network firewall |
| SSH rule | `aws_vpc_security_group_ingress_rule.allow_ssh` | TCP 22 from the lab client IP `/32` |
| HTTP rule | `aws_vpc_security_group_ingress_rule.allow_http` | TCP 80 from `0.0.0.0/0` |
| Egress rule | `aws_vpc_security_group_egress_rule.allow_all_outbound` | All outbound traffic |
| EC2 instance | `aws_instance.main` | `t2.micro`, Amazon Linux 2023, public IP enabled |
| S3 bucket | `aws_s3_bucket.app_logs` | Lab application-log bucket |

The SSH CIDR in the lab was `103.248.73.76/32`. Replace it with your own current public IPv4 address before reusing the configuration. Do not open SSH to `0.0.0.0/0`.

## Key concepts demonstrated

### Provider configuration and lock file

`providers.tf` declares the HashiCorp AWS provider with the version constraint `~> 5.0` and configures `ap-south-1`. `terraform init` selected AWS provider `5.100.0`; `.terraform.lock.hcl` records the selected provider version and checksums. Commit the lock file, but do not commit `.terraform/` or state files.

### Implicit dependencies

Terraform infers dependencies from references such as:

- `aws_subnet.public` references `aws_vpc.main.id`.
- `aws_route_table.public` references `aws_internet_gateway.igw.id` in its default route.
- `aws_instance.main` references the subnet ID and Security Group ID.
- Standalone Security Group rules reference `aws_security_group.main.id`.

### Explicit dependency with `depends_on`

The S3 bucket does not need an EC2 attribute as an input, but this lab deliberately requires it to be created after EC2. The configuration therefore includes:

```hcl
depends_on = [aws_instance.main]
```

The DOT graph confirms the dependency edge `aws_s3_bucket.app_logs -> aws_instance.main` (resource → dependency).

### Standalone Security Group rules

The lab uses `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule` instead of inline `ingress` and `egress` blocks. Keep standalone rules consistent; do not mix inline rules or the legacy `aws_security_group_rule` resource for the same Security Group.

### Lifecycle meta-arguments

The EC2 resource was used to demonstrate:

- `create_before_destroy = true`: changing the AMI caused Terraform to create a replacement EC2 instance before terminating the old instance. The new instance used AMI `ami-03bdb1b129bc4e668`; the original instance was then terminated.
- `prevent_destroy = true`: `terraform plan -destroy` failed with an `Instance cannot be destroyed` error while the rule was configured. No destruction occurred during this test. The rule was then removed so cleanup could proceed.
- `ignore_changes = [tags]`: changing the configured Name tag did not produce a Terraform update. AWS retained the existing tag value `TerraWeek-Server`, demonstrating that Terraform ignored the tag difference.

The final retained EC2 lifecycle block is:

```hcl
lifecycle {
  create_before_destroy = true
  ignore_changes        = [tags]
}
```

`prevent_destroy` is intentionally absent from the final configuration so that normal cleanup is possible.

## Run the lab

From this directory:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

After applying, verify resources with AWS CLI commands such as `describe-vpcs`, `describe-subnets`, `describe-route-tables`, `describe-security-group-rules`, `describe-instances`, and `s3api head-bucket`.

Generate the Terraform dependency graph:

```bash
terraform graph > dependency-graph.dot
```

If Graphviz is installed and available on `PATH`:

```bash
dot -Tpng dependency-graph.dot -o dependency-graph.png
```

For the Windows Git Bash environment used in this lab, Graphviz was invoked by its full executable path:

```bash
"/c/Program Files/Graphviz/bin/dot.exe" -Tpng dependency-graph.dot -o dependency-graph.png
```

## Cleanup

The S3 bucket was checked and confirmed empty (`KeyCount: 0`) before destroy. After removing `prevent_destroy`, the final command was:

```bash
terraform destroy -auto-approve
terraform state list
```

Terraform reported `Destroy complete! Resources: 11 destroyed.` The subsequent `terraform state list` returned no resource addresses.

## Repository safety

The repository `.gitignore` excludes:

- `.terraform/`
- `*.tfstate` and `*.tfstate.*`
- `*.tfplan`
- `*.tfvars` and `*.tfvars.json`
- `.env`

Commit `.tf` files, `.terraform.lock.hcl`, the DOT graph, and screenshots. Never commit Terraform state, local credentials, or secret variable files.

## Screenshots

Screenshots are stored outside this Terraform project directory:

- Day 62: [`../screenshots/day-62/`](../screenshots/day-62/)
- Day 63: [`../screenshots/day-63/`](../screenshots/day-63/)

Day 63 contains 16 captured screenshots. Screenshots 08–10 were not captured and are intentionally omitted.

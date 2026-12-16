resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-vpc"
  })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[0]

  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-subnet"
  })
}


resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-igw"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  # Route internet-bound traffic through the Internet Gateway
  route {
    cidr_block = var.public_cidr
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-public-rt"
  })
}

resource "aws_route_table_association" "public_association" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}


resource "aws_security_group" "main" {
  name        = "${local.name_prefix}-sg"
  description = "Security group for ${local.name_prefix}"
  vpc_id      = aws_vpc.main.id

  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "allow_ports" {
  for_each = {
    for port in var.allowed_ports : tostring(port) => port
  }

  security_group_id = aws_security_group.main.id

  cidr_ipv4 = each.value == 22 ? var.ssh_cidr : var.public_cidr

  from_port   = each.value
  to_port     = each.value
  ip_protocol = "tcp"

  description = each.value == 22 ? "SSH from configured IP" : "Public TCP port"

}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.main.id
  cidr_ipv4         = var.public_cidr
  ip_protocol       = "-1"

  description = "Allow all outbound traffic"
}

resource "aws_instance" "main" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.main.id]
  associate_public_ip_address = true

  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-server"
  })

  lifecycle {
    create_before_destroy = true
  }

}

resource "aws_s3_bucket" "app_logs" {
  bucket     = "${local.name_prefix}-app-logs"
  depends_on = [aws_instance.main]
  tags = merge(var.extra_tags, local.common_tags, {
    Name = "${local.name_prefix}-app-logs"
  })
}
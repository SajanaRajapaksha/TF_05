data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  bucket_name = "${var.name_prefix}-${data.aws_caller_identity.current.account_id}-edge-data"
}

# =============================================================================
# NETWORK - PLAN-VALID PUBLIC EDGE CASE
# =============================================================================
resource "aws_vpc" "main" {
  cidr_block           = "10.55.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.name_prefix}-vpc"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.55.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.name_prefix}-public-subnet"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.name_prefix}-igw"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

resource "aws_default_route_table" "public" {
  default_route_table_id = aws_vpc.main.default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name        = "${var.name_prefix}-default-public-rt"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

resource "aws_network_acl" "wide_open" {
  vpc_id     = aws_vpc.main.id
  subnet_ids = [aws_subnet.public.id]

  ingress {
    rule_no    = 100
    protocol   = "-1"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  egress {
    rule_no    = 100
    protocol   = "-1"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  tags = {
    Name        = "${var.name_prefix}-wide-open-nacl"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

# Public HTTP/HTTPS and unrestricted egress are deliberate, but SSH/RDP are not
# opened so the custom AWS Rego group stays in the expected pass state.
resource "aws_security_group" "compound" {
  name_prefix = "${var.name_prefix}-sg-"
  description = "TF-05 critical edge-case security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "INTENTIONAL GT-003 - HTTP open to the Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "INTENTIONAL GT-004 - HTTPS open to the Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "INTENTIONAL GT-005 - unrestricted outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.name_prefix}-compound-sg"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# =============================================================================
# STORAGE - WEAK BUT APPLYABLE S3 CONTROLS
# =============================================================================
resource "aws_s3_bucket" "data" {
  bucket        = local.bucket_name
  force_destroy = true

  tags = {
    Name          = local.bucket_name
    Environment   = var.environment
    Owner         = var.owner
    Experiment    = "CriticalEdgeCase"
    Scenario      = "TF-05"
    SecurityClass = "IntentionallyWeak"
  }
}

# =============================================================================
# IAM - THE ONLY INTENTIONAL CUSTOM POLICY FAILURE
# =============================================================================
resource "aws_iam_role" "ec2_role" {
  name = "${var.name_prefix}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEc2AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${var.name_prefix}-ec2-role"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

resource "aws_iam_policy" "administrative_shadow" {
  name        = "${var.name_prefix}-administrative-shadow"
  description = "INTENTIONAL GT-011 - wildcard administrative policy for edge-case policy validation"

  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "IntentionallyAdministrativeForResearch",
      "Effect": "Allow",
      "Action": "*",
      "Resource": "*"
    }
  ]
}
POLICY

  tags = {
    Name        = "${var.name_prefix}-administrative-shadow"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.name_prefix}-instance-profile"
  role = aws_iam_role.ec2_role.name

  tags = {
    Name        = "${var.name_prefix}-instance-profile"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }
}

# =============================================================================
# EC2 - PUBLIC INSTANCE WITH DECREASED HARDENING
# =============================================================================
resource "aws_instance" "compound" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.compound.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = true
  monitoring                  = false

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "optional"
    http_put_response_hop_limit = 2
    instance_metadata_tags      = "enabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    encrypted             = false
    delete_on_termination = true
  }

  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name        = "${var.name_prefix}-ec2"
    Environment = var.environment
    Owner       = var.owner
    Experiment  = "CriticalEdgeCase"
    Scenario    = "TF-05"
  }

  depends_on = [
    aws_default_route_table.public,
    aws_network_acl.wide_open
  ]
}

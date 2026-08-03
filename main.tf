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
  bucket_name = "${var.name_prefix}-${data.aws_caller_identity.current.account_id}-data"

  secure_tags = {
    Environment = "research"
    Owner       = "MScResearch"
    Experiment  = "CompoundRisk"
  }
}

# =============================================================================
# NETWORK — VALID TOPOLOGY WITH INTENTIONAL PUBLIC EXPOSURE
# =============================================================================
resource "aws_vpc" "main" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-vpc"
  })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.50.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-public-subnet"
  })
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-igw"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-public-rt"
  })
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# INTENTIONAL GT-001 / GT-002 / GT-003
# - SSH/22 open to the world
# - HTTP/80 open to the world
# - unrestricted outbound traffic
resource "aws_security_group" "compound" {
  name_prefix = "${var.name_prefix}-sg-"
  description = "TF-05 compound-risk security group for controlled research"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "INTENTIONAL GT-001 - SSH open to the Internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "INTENTIONAL GT-002 - HTTP open to the Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "INTENTIONAL GT-003 - unrestricted outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-compound-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# =============================================================================
# STORAGE — MULTIPLE INTENTIONAL WEAKNESSES
# =============================================================================
# INTENTIONAL GT-005 / GT-006 / GT-007 / GT-008 / GT-009
# - no explicit KMS-backed encryption configuration
# - no versioning configuration
# - no bucket-level Public Access Block resource
# - no server access logging
# - Environment and Owner tags deliberately omitted
#
# Important: modern S3 still provides service-default SSE-S3 encryption for new
# objects. GT-005 is therefore specifically an explicit KMS-control weakness.
resource "aws_s3_bucket" "data" {
  bucket        = local.bucket_name
  force_destroy = true

  tags = {
    Name          = local.bucket_name
    Experiment    = "CompoundRisk"
    SecurityClass = "IntentionallyInsecure"
  }
}

# =============================================================================
# IAM — ADMINISTRATIVE INLINE POLICY ATTACHED TO THE EC2 WORKLOAD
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

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-ec2-role"
  })
}

# INTENTIONAL GT-010 / GT-011
# Full administrative permissions are deliberately granted for the experiment.
resource "aws_iam_role_policy" "excessive" {
  name = "${var.name_prefix}-intentionally-administrative"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "IntentionallyAdministrativeForResearch"
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.name_prefix}-instance-profile"
  role = aws_iam_role.ec2_role.name

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-instance-profile"
  })
}

# =============================================================================
# EC2 — COMPOUND-RISK WORKLOAD
# =============================================================================
# INTENTIONAL GT-004: a public IPv4 address is explicitly assigned.
#
# Secure controls intentionally retained:
# - no SSH key pair is provisioned
# - no user_data or web server is installed
# - IMDSv2 is required
# - encrypted gp3 root volume
# - detailed monitoring enabled
# - EBS optimization enabled
# - subnet itself does not auto-assign public IP addresses
#
# The EC2 instance is deliberately attached to the administrative IAM role so
# the experiment represents interacting network + identity risk rather than two
# unrelated scanner findings.
resource "aws_instance" "compound" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.compound.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = true

  ebs_optimized = true
  monitoring    = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 8
    encrypted             = true
    delete_on_termination = true
  }

  credit_specification {
    cpu_credits = "standard"
  }

  tags = merge(local.secure_tags, {
    Name = "${var.name_prefix}-ec2"
  })

  depends_on = [
    aws_route_table_association.public,
    aws_iam_role_policy.excessive
  ]
}

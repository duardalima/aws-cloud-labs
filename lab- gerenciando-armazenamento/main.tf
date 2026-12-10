############################################
# Dados auxiliares
############################################

data "aws_availability_zones" "available" {
  state = "available"
}

# AMI mais recente do Amazon Linux 2023
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Faixas de IP do EC2 Instance Connect na região (para liberar a porta 22)
data "aws_ip_ranges" "ec2_instance_connect" {
  services = ["ec2_instance_connect"]
  regions  = [var.region]
}

locals {
  az  = data.aws_availability_zones.available.names[0]
  ami = nonsensitive(data.aws_ssm_parameter.al2023.value)
}

############################################
# Rede: VPC + sub-rede pública
############################################

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.project_name}-vpc" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "${var.project_name}-igw" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = local.az
  map_public_ip_on_launch = true

  tags = { Name = "${var.project_name}-public-subnet" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "${var.project_name}-public-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "instances" {
  name        = "${var.project_name}-instances-sg"
  description = "SSH via EC2 Instance Connect para Command Host e Processor"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH (EC2 Instance Connect + CIDRs extras)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = concat(data.aws_ip_ranges.ec2_instance_connect.cidr_blocks, var.extra_ssh_cidrs)
  }

  egress {
    description = "Saida liberada"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-instances-sg" }
}

############################################
# Bucket S3
############################################

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "images" {
  bucket        = "${var.project_name}-${random_id.bucket_suffix.hex}"
  force_destroy = true # laboratório: permite destruir mesmo com objetos/versões

  tags = { Name = "${var.project_name}-bucket" }
}

resource "aws_s3_bucket_public_access_block" "images" {
  bucket                  = aws_s3_bucket.images.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "images" {
  count  = var.enable_s3_versioning ? 1 : 0
  bucket = aws_s3_bucket.images.id

  versioning_configuration {
    status = "Enabled"
  }
}

############################################
# IAM - Processor (perfil S3BucketAccess)
############################################

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "processor" {
  name               = "S3BucketAccess"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

data "aws_iam_policy_document" "s3_access" {
  statement {
    sid       = "ListBucket"
    actions   = ["s3:ListBucket", "s3:ListBucketVersions", "s3:GetBucketVersioning"]
    resources = [aws_s3_bucket.images.arn]
  }

  statement {
    sid = "ObjectAccess"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = ["${aws_s3_bucket.images.arn}/*"]
  }
}

resource "aws_iam_role_policy" "processor_s3" {
  name   = "S3BucketAccess"
  role   = aws_iam_role.processor.id
  policy = data.aws_iam_policy_document.s3_access.json
}

resource "aws_iam_instance_profile" "processor" {
  name = "S3BucketAccess"
  role = aws_iam_role.processor.name
}

############################################
# IAM - Command Host (gerencia EC2/EBS snapshots)
############################################

resource "aws_iam_role" "command_host" {
  name               = "${var.project_name}-command-host"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

data "aws_iam_policy_document" "command_host" {
  statement {
    sid       = "Describe"
    actions   = ["ec2:Describe*"]
    resources = ["*"]
  }

  statement {
    sid = "Snapshots"
    actions = [
      "ec2:CreateSnapshot",
      "ec2:DeleteSnapshot",
      "ec2:CreateTags",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "StartStopInstances"
    actions   = ["ec2:StartInstances", "ec2:StopInstances"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "command_host" {
  name   = "ManageSnapshots"
  role   = aws_iam_role.command_host.id
  policy = data.aws_iam_policy_document.command_host.json
}

resource "aws_iam_instance_profile" "command_host" {
  name = "${var.project_name}-command-host"
  role = aws_iam_role.command_host.name
}

############################################
# Instâncias EC2
############################################

resource "aws_instance" "command_host" {
  ami                    = local.ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.instances.id]
  iam_instance_profile   = aws_iam_instance_profile.command_host.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required" # IMDSv2
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    region              = var.region
    bucket_name         = aws_s3_bucket.images.bucket
    install_snapshotter = true
    snapshotter_py      = file("${path.module}/scripts/snapshotter_v2.py")
  })
  user_data_replace_on_change = true

  tags = { Name = "Command Host" }
}

resource "aws_instance" "processor" {
  ami                    = local.ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.instances.id]
  iam_instance_profile   = aws_iam_instance_profile.processor.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required" # IMDSv2
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    region              = var.region
    bucket_name         = aws_s3_bucket.images.bucket
    install_snapshotter = false
    snapshotter_py      = ""
  })
  user_data_replace_on_change = true

  tags = { Name = "Processor" }
}

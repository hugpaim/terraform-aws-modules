cat > environments/prod/main.tf << 'EOF'
terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Environment = "prod"
      Project     = var.project_name
      ManagedBy   = "terraform"
    }
  }
}

module "vpc" {
  source             = "../../modules/vpc"
  name               = "${var.project_name}-prod"
  cidr               = "10.1.0.0/16"
  azs                = data.aws_availability_zones.available.names
  public_subnets     = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
  private_subnets    = ["10.1.10.0/24", "10.1.20.0/24", "10.1.30.0/24"]
  enable_nat_gateway = true
}

module "iam" {
  source              = "../../modules/iam"
  role_name           = "${var.project_name}-prod-role"
  s3_buckets          = [module.s3.bucket_arn]
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  ]
}

module "ec2" {
  source               = "../../modules/ec2"
  name                 = "${var.project_name}-prod-server"
  ami                  = data.aws_ami.amazon_linux.id
  instance_type        = "t3.small"
  subnet_id            = module.vpc.private_subnet_ids[0]
  vpc_id               = module.vpc.vpc_id
  iam_instance_profile = module.iam.instance_profile_name
  detailed_monitoring  = true
  root_volume_size     = 30

  ingress_rules = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [module.vpc.vpc_cidr]
      description = "HTTP from VPC only"
    },
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [module.vpc.vpc_cidr]
      description = "HTTPS from VPC only"
    }
  ]
}

module "s3" {
  source         = "../../modules/s3"
  bucket_name    = "${var.project_name}-prod-${data.aws_caller_identity.current.account_id}"
  versioning     = true
  lifecycle_days = 90
  force_destroy  = false
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "state"
    values = ["available"]
  }
}
EOF

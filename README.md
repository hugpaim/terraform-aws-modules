# 🏗️ terraform-aws-modules

> Reusable Terraform modules for AWS infrastructure — VPC, EC2, S3 and IAM, with ready-to-use dev and prod environments.

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=flat-square&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-FF9900?style=flat-square&logo=amazonaws&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)

---

## 📐 Architecture

```
terraform-aws-modules/
├── modules/
│   ├── vpc/        # VPC, subnets, IGW, route tables, NAT gateway
│   ├── ec2/        # EC2 instances, security groups, key pairs
│   ├── s3/         # S3 buckets with versioning, encryption, lifecycle
│   └── iam/        # IAM roles, policies, instance profiles
├── environments/
│   ├── dev/        # Dev environment (uses all modules)
│   └── prod/       # Prod environment (HA, multi-AZ)
└── examples/       # Standalone usage examples per module
```

## 🚀 Quick Start

```bash
# 1. Clone
git clone https://github.com/hugpaim/terraform-aws-modules.git
cd terraform-aws-modules

# 2. Configure AWS credentials
export AWS_PROFILE=your-profile
# or
aws configure

# 3. Deploy dev environment
cd environments/dev
terraform init
terraform plan
terraform apply
```

## 📦 Modules

### VPC (`modules/vpc`)
Creates a production-ready VPC with public/private subnets across multiple AZs.

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name               = "my-vpc"
  cidr               = "10.0.0.0/16"
  azs                = ["eu-west-1a", "eu-west-1b"]
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets    = ["10.0.10.0/24", "10.0.20.0/24"]
  enable_nat_gateway = true
}
```

### EC2 (`modules/ec2`)
Launches EC2 instances with security groups and optional key pair.

```hcl
module "ec2" {
  source = "../../modules/ec2"

  name              = "web-server"
  ami               = "ami-0c02fb55956c7d316"  # Amazon Linux 2023
  instance_type     = "t3.micro"
  subnet_id         = module.vpc.public_subnet_ids[0]
  vpc_id            = module.vpc.vpc_id
  key_name          = "my-key"
  user_data_script  = file("scripts/install.sh")
}
```

### S3 (`modules/s3`)
Creates S3 buckets with versioning, encryption and lifecycle rules.

```hcl
module "s3" {
  source = "../../modules/s3"

  bucket_name       = "my-app-bucket-prod"
  versioning        = true
  lifecycle_days    = 90
  force_destroy     = false
}
```

### IAM (`modules/iam`)
Creates IAM roles and policies for EC2 instance profiles.

```hcl
module "iam" {
  source = "../../modules/iam"

  role_name   = "ec2-app-role"
  s3_buckets  = [module.s3.bucket_arn]
}
```

## 🌍 Environments

| Environment | Description |
|-------------|-------------|
| `dev`       | Single AZ, t3.micro, no NAT gateway (cost optimised) |
| `prod`      | Multi-AZ, t3.small+, NAT gateway, S3 versioning enabled |

## ⚙️ Requirements

| Tool | Version |
|------|---------|
| Terraform | >= 1.6 |
| AWS CLI | >= 2.0 |
| AWS Provider | ~> 5.0 |

---

> Part of [@hugpaim](https://github.com/hugpaim) DevOps portfolio

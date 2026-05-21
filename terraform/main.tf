terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "eks-stack-bucket"
    key            = "devsu-demo-java/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-lock"
    profile        = "demo"
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "demo"

  default_tags {
    tags = {
      Project     = var.app_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

# ─── Módulos ──────────────────────────────────────────────────────────────────

module "vpc" {
  source = "./modules/vpc"

  app_name     = var.app_name
  cluster_name = var.cluster_name
  vpc_cidr     = var.vpc_cidr
  azs          = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "eks" {
  source = "./modules/eks"

  app_name           = var.app_name
  cluster_name       = var.cluster_name
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids
  node_instance_type = var.node_instance_type
  node_desired_count = var.node_desired_count
  node_min_count     = var.node_min_count
  node_max_count     = var.node_max_count
}

module "ecr" {
  source = "./modules/ecr"

  app_name = var.app_name
}

module "iam" {
  source = "./modules/iam"

  app_name    = var.app_name
  github_org  = var.github_org
  github_repo = var.github_repo
  ecr_arn     = module.ecr.repository_arn
  eks_arn     = module.eks.cluster_arn
}

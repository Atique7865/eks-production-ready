terraform {
  required_version = ">= 1.0"

  backend "s3" {
    bucket         = "atique-eks-terraform-state"
    key            = "eks/terraform.tfstate"
    region         = "ap-northeast-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
  }

  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = var.region
}

module "vpc" {
  source = "./modules/vpc"
  name   = "eks-vpc"
  cidr   = "10.0.0.0/16"
  azs             = var.azs
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets
  tags = var.tags
}

module "iam" {
  source = "./modules/iam"
  name_prefix = var.name_prefix
}

module "eks" {
  source = "./modules/eks"
  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets
  cluster_iam_role_arn = module.iam.cluster_role_arn
  node_iam_role_arn    = module.iam.node_role_arn
  tags = var.tags
}

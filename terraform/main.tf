terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "networking" {
  source               = "./modules/networking"
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "security" {
  source      = "./modules/security"
  environment = var.environment
  vpc_id      = module.networking.vpc_id
}

module "compute" {
  source                    = "./modules/compute"
  environment               = var.environment
  vpc_id                    = module.networking.vpc_id
  public_subnet_ids         = module.networking.public_subnet_ids
  private_subnet_ids        = module.networking.private_subnet_ids
  alb_sg_id                 = module.security.alb_sg_id
  backend_sg_id             = module.security.backend_sg_id
  ec2_instance_profile_name = module.security.ec2_instance_profile_name
}

module "storage" {
  source             = "./modules/storage"
  environment        = var.environment
  private_subnet_ids = module.networking.private_subnet_ids
  redis_sg_id        = module.security.redis_sg_id
}

module "monitoring" {
  source      = "./modules/monitoring"
  environment = var.environment
  asg_name    = module.compute.asg_name
}
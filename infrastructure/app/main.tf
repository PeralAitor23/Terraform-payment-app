terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  backend "local" {}
}

provider "aws" {
  region = var.region
}

# Lee los outputs de global (VPC, subredes y security groups)
data "terraform_remote_state" "network" {
  backend = "local"
  config = {
    path = "../global/terraform.tfstate"
  }
}

# Busca la AMI más reciente de Amazon Linux 2023
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Crea el bastion, la EC2 de Payment, el ALB y el RDS con la plantilla de module_app
module "payment" {
  source = "./module_app"

  name     = var.name
  ami      = data.aws_ami.al2023.id
  key_name = var.key_name
  repo_url = var.repo_url

  vpc_id             = data.terraform_remote_state.network.outputs.vpc_id
  public_subnet_ids  = data.terraform_remote_state.network.outputs.public_subnet_ids
  private_subnet_ids = data.terraform_remote_state.network.outputs.private_subnet_ids
  alb_sg_id          = data.terraform_remote_state.network.outputs.alb_sg_id
  bastion_sg_id      = data.terraform_remote_state.network.outputs.bastion_sg_id
  app_sg_id          = data.terraform_remote_state.network.outputs.app_sg_id
  rds_sg_id          = data.terraform_remote_state.network.outputs.rds_sg_id
}

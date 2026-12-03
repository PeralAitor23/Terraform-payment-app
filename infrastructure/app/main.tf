terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "local" {}
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
    }
  }
}

# Lee los outputs del estado del proyecto global (VPC, subredes y SGs ya creados)
data "terraform_remote_state" "vpc" {
  backend = "local"

  config = {
    path = "../global/terraform.tfstate"
  }
}

# Busca en AWS la AMI más reciente de Amazon Linux 2023 (en vez de poner un ID fijo)
data "aws_ami" "al2023" {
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
}

# Instancia del módulo module_app con valores concretos
module "payment" {
  source = "./module_app"

  project_name = var.project_name
  ami          = data.aws_ami.al2023.id

  # Red: valores que vienen del estado de global
  vpc_id                    = data.terraform_remote_state.vpc.outputs.vpc_id
  public_subnet_1_id        = data.terraform_remote_state.vpc.outputs.public_subnet_1_id
  public_subnet_2_id        = data.terraform_remote_state.vpc.outputs.public_subnet_2_id
  private_subnet_1_id       = data.terraform_remote_state.vpc.outputs.private_subnet_1_id
  alb_security_group_id     = data.terraform_remote_state.vpc.outputs.alb_security_group_id
  bastion_security_group_id = data.terraform_remote_state.vpc.outputs.bastion_security_group_id
  app_security_group_id     = data.terraform_remote_state.vpc.outputs.app_security_group_id

  # Instancias
  bastion_instance_type = var.bastion_instance_type
  app_instance_type     = var.app_instance_type
  key_name              = var.key_name
  private_key_path      = var.private_key_path

  # Aplicación
  repo_url = var.repo_url
}

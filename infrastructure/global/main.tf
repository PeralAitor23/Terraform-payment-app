terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # El estado se guarda en local (infrastructure/global/terraform.tfstate).
  # El proyecto app lo lee con terraform_remote_state para usar la VPC, subredes y SGs.
  backend "local" {}
}

provider "aws" {
  region = var.region

  # Etiquetas que se añaden a todos los recursos creados por este proyecto
  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
    }
  }
}

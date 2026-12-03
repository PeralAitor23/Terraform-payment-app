terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # El estado se guarda en este directorio (terraform.tfstate). El proyecto app lo lee.
  backend "local" {}
}

provider "aws" {
  region = var.region
}

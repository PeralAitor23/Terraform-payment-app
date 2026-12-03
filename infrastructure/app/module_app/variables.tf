variable "name" {
  type = string
}

variable "ami" {
  type = string
}

variable "key_name" {
  type = string
}

variable "repo_url" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "alb_sg_id" {
  type = string
}

variable "bastion_sg_id" {
  type = string
}

variable "app_sg_id" {
  type = string
}

variable "rds_sg_id" {
  type = string
}

variable "project_name" {
  type = string
}

variable "ami" {
  description = "AMI de las instancias"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_1_id" {
  type = string
}

variable "public_subnet_2_id" {
  type = string
}

variable "private_subnet_1_id" {
  type = string
}

variable "alb_security_group_id" {
  type = string
}

variable "bastion_security_group_id" {
  type = string
}

variable "app_security_group_id" {
  type = string
}

variable "bastion_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "app_instance_type" {
  type    = string
  default = "t3.small"
}

variable "key_name" {
  type    = string
  default = "vockey"
}

variable "private_key_path" {
  type = string
}

variable "repo_url" {
  type = string
}

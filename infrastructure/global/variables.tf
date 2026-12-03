variable "region" {
  description = "Región de AWS donde se crean los recursos"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefijo para los nombres y etiquetas de los recursos"
  type        = string
  default     = "macc-payment"
}

variable "vpc_cidr" {
  description = "Rango de IPs de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  description = "Rango de IPs de la subred pública 1"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  description = "Rango de IPs de la subred pública 2"
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_subnet_1_cidr" {
  description = "Rango de IPs de la subred privada 1"
  type        = string
  default     = "10.0.3.0/24"
}

variable "private_subnet_2_cidr" {
  description = "Rango de IPs de la subred privada 2"
  type        = string
  default     = "10.0.4.0/24"
}

variable "availability_zones" {
  description = "Zonas de disponibilidad (una subred pública y una privada en cada una)"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "ssh_allowed_cidr" {
  description = "Rango de IPs que puede entrar por SSH al bastion (mejor poner tu IP/32)"
  type        = string
  default     = "0.0.0.0/0"
}

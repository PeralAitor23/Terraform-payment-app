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

variable "bastion_instance_type" {
  description = "Tipo de instancia del bastion"
  type        = string
  default     = "t3.micro"
}

variable "app_instance_type" {
  description = "Tipo de instancia de la EC2 de Payment"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Nombre del par de claves en AWS (en el Learner Lab es vockey)"
  type        = string
  default     = "vockey"
}

variable "private_key_path" {
  description = "Ruta local al .pem del par de claves"
  type        = string
  default     = "./key/vockey.pem"
}

variable "repo_url" {
  description = "URL HTTPS del repositorio público con payment-app (se da valor en terraform.tfvars)"
  type        = string
}

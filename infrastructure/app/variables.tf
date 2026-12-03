variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefijo de los nombres de los recursos"
  type        = string
  default     = "macc-payment"
}

variable "key_name" {
  description = "Par de claves de AWS para entrar por SSH (en el Learner Lab es vockey)"
  type        = string
  default     = "vockey"
}

variable "repo_url" {
  description = "URL del repositorio público con la carpeta payment-app"
  type        = string
}

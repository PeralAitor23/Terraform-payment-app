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

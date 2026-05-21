variable "app_name" {
  description = "Nombre de la aplicación, prefijo del repositorio"
  type        = string
}

variable "tagged_images_to_keep" {
  description = "Número de imágenes tagged a conservar"
  type        = number
  default     = 10
}

variable "untagged_expiry_days" {
  description = "Días tras los cuales expirar imágenes sin tag"
  type        = number
  default     = 7
}

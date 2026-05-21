variable "app_name" {
  description = "Nombre de la aplicación, prefijo de recursos"
  type        = string
}

variable "cluster_name" {
  description = "Nombre del cluster EKS (usado en tags de subnets)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block de la VPC"
  type        = string
}

variable "azs" {
  description = "Lista de Availability Zones donde crear las subnets (mínimo 2)"
  type        = list(string)
}

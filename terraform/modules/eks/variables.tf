variable "app_name" {
  description = "Nombre de la aplicación, prefijo de recursos"
  type        = string
}

variable "cluster_name" {
  description = "Nombre del cluster EKS"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se desplegará el cluster"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs de subnets privadas para los nodos"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "IDs de subnets públicas para el load balancer"
  type        = list(string)
}

variable "node_instance_type" {
  description = "Tipo de instancia EC2 para los nodos"
  type        = string
  default     = "t3.medium"
}

variable "node_desired_count" {
  description = "Número deseado de nodos"
  type        = number
  default     = 2
}

variable "node_min_count" {
  description = "Número mínimo de nodos"
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Número máximo de nodos"
  type        = number
  default     = 4
}

variable "aws_region" {
  description = "AWS region donde se crearán los recursos"
  type        = string
  default     = "us-east-1"
}

variable "app_name" {
  description = "Nombre de la aplicación, usado como prefijo en todos los recursos"
  type        = string
  default     = "devsu-demo-java"
}

variable "environment" {
  description = "Entorno de despliegue (dev / staging / prod)"
  type        = string
  default     = "prod"
}

variable "cluster_name" {
  description = "Nombre del cluster EKS"
  type        = string
  default     = "devsu-demo-java-cluster"
}

variable "vpc_cidr" {
  description = "CIDR block de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_type" {
  description = "Tipo de instancia EC2 para los nodos EKS"
  type        = string
  default     = "t3.medium"
}

variable "node_desired_count" {
  description = "Número deseado de nodos EKS"
  type        = number
  default     = 2
}

variable "node_min_count" {
  description = "Número mínimo de nodos EKS"
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Número máximo de nodos EKS"
  type        = number
  default     = 4
}

variable "github_org" {
  description = "Organización o usuario de GitHub dueño del repositorio"
  type        = string
}

variable "github_repo" {
  description = "Nombre del repositorio GitHub"
  type        = string
  default     = "devsu-demo-devops-java"
}

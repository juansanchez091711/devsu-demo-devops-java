variable "app_name" {
  description = "Nombre de la aplicación, prefijo de recursos IAM"
  type        = string
}

variable "github_org" {
  description = "Organización o usuario de GitHub"
  type        = string
}

variable "github_repo" {
  description = "Nombre del repositorio GitHub"
  type        = string
}

variable "ecr_arn" {
  description = "ARN del repositorio ECR al que se dará acceso"
  type        = string
}

variable "eks_arn" {
  description = "ARN del cluster EKS al que se dará acceso"
  type        = string
}

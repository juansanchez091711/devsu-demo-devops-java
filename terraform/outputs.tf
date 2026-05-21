output "cluster_name" {
  description = "Nombre del cluster EKS — usar como AWS_EKS_CLUSTER en GitHub Secrets"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint del API server de EKS"
  value       = module.eks.cluster_endpoint
}

output "ecr_repository_url" {
  description = "URL del repositorio ECR — usar como registry en el pipeline"
  value       = module.ecr.repository_url
}

output "github_actions_role_arn" {
  description = "ARN del rol IAM para GitHub Actions — usar como AWS_ROLE_ARN en GitHub Secrets"
  value       = module.iam.github_actions_role_arn
}

output "vpc_id" {
  description = "ID de la VPC creada"
  value       = module.vpc.vpc_id
}

output "aws_region" {
  description = "Región AWS — usar como AWS_REGION en GitHub Secrets"
  value       = var.aws_region
}

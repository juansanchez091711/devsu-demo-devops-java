output "github_actions_role_arn" {
  description = "ARN del rol IAM para GitHub Actions — configurar como AWS_ROLE_ARN en GitHub Secrets"
  value       = aws_iam_role.github_actions.arn
}

output "oidc_provider_arn" {
  description = "ARN del OIDC provider de GitHub Actions"
  value       = aws_iam_openid_connect_provider.github.arn
}

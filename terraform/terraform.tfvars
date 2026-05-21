# Copiar este archivo a terraform.tfvars y completar los valores
# cp terraform.tfvars.example terraform.tfvars

aws_region   = "us-east-1"
app_name     = "devsu-demo-java"
environment  = "prod"
cluster_name = "devsu-demo-java-cluster"

vpc_cidr           = "10.0.0.0/16"
node_instance_type = "t3.medium"
node_desired_count = 2
node_min_count     = 1
node_max_count     = 4

github_org  = "juansanchez091711"
github_repo = "devsu-demo-devops-java"

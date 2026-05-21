# Demo DevOps Java

API REST construida con Spring Boot 3 y Java 17, diseñada para gestión de usuarios. Incluye pipeline CI/CD hacia AWS EKS y soporte para despliegue local con Docker.

---

## Tabla de contenidos

- [Tecnologías](#tecnologías)
- [Arquitectura](#arquitectura)
- [Requisitos previos](#requisitos-previos)
- [Variables de entorno](#variables-de-entorno)
- [Ejecución local](#ejecución-local)
  - [Con Maven](#con-maven)
  - [Con Docker](#con-docker)
- [API Endpoints](#api-endpoints)
- [Tests](#tests)
- [Estructura del proyecto](#estructura-del-proyecto)
- [CI/CD Pipeline](#cicd-pipeline)
  - [Flujo del pipeline](#flujo-del-pipeline)
  - [GitHub Secrets requeridos](#github-secrets-requeridos)
- [Kubernetes](#kubernetes)
- [Terraform (IaC)](#terraform-iac)

---

## Tecnologías

| Tecnología | Versión |
|---|---|
| Java | 17 |
| Spring Boot | 3.0.5 |
| Maven | 3.9+ |
| Base de datos | H2 (embebida) |
| Docker | 20+ |
| Kubernetes | 1.28+ |
| Terraform | 1.5+ |

---

## Arquitectura

### Diagrama de arquitectura general

```mermaid
graph TB
    subgraph Internet
        User([Usuario / Cliente])
    end

    subgraph AWS["AWS Cloud"]
        subgraph VPC["VPC (10.0.0.0/16)"]
            subgraph PublicSubnets["Subnets Públicas"]
                ALB[Application Load Balancer\nHTTPS :443]
                NAT[NAT Gateways]
            end

            subgraph PrivateSubnets["Subnets Privadas"]
                subgraph EKS["EKS Cluster"]
                    subgraph NS["Namespace: ns-java"]
                        Pod1[Pod 1\nSpring Boot :8000]
                        Pod2[Pod 2\nSpring Boot :8000]
                        SVC[Service\nClusterIP :80]
                        HPA[HorizontalPodAutoscaler\nmin:1 max:3]
                        SECRET[Secret\napp-java-secret]
                    end
                    NodeGroup[Node Group\nt3.medium]
                end
            end
        end

        ECR[Amazon ECR\nDocker Registry]
        ACM[ACM\nSSL Certificate]
    end

    subgraph GitHub["GitHub"]
        Repo[Repository]
        Actions[GitHub Actions\nCI/CD Pipeline]
    end

    User -->|HTTPS| ALB
    ALB -->|HTTP :80| SVC
    ALB --- ACM
    SVC --> Pod1
    SVC --> Pod2
    HPA -.->|escala| Pod1
    HPA -.->|escala| Pod2
    SECRET -.->|env vars| Pod1
    SECRET -.->|env vars| Pod2
    Pod1 & Pod2 --- NodeGroup

    Repo --> Actions
    Actions -->|docker push| ECR
    Actions -->|kubectl apply| EKS
    ECR -->|pull image| NodeGroup
    NAT --> Internet
```

---

### Diagrama de recursos Kubernetes

```mermaid
graph LR
    subgraph ns-java["Namespace: ns-java"]
        ING[Ingress\nALB + TLS\nprueba.appjava.domain.com]
        SVC[Service\nClusterIP\nport 80 → 8000]
        DEPLOY[Deployment\napp-java\n2 réplicas]
        POD1[Pod 1]
        POD2[Pod 2]
        HPA[HPA\nmin:1 / max:3\nCPU 70%]
        SECRET[Secret\napp-java-secret]
        CM[ConfigMap\nenv vars no sensibles]
    end

    ING --> SVC
    SVC --> DEPLOY
    DEPLOY --> POD1
    DEPLOY --> POD2
    HPA -.->|autoscale| DEPLOY
    SECRET -.->|env vars| POD1
    SECRET -.->|env vars| POD2
```

---

## Requisitos previos

- Java 17
- Maven 3.9+
- Docker (para despliegue con contenedor)
- AWS CLI + kubectl (para despliegue en EKS)
- Terraform 1.5+ (para infraestructura como código)

---

## Variables de entorno

| Variable | Descripción | Valor por defecto |
|---|---|---|
| `PORT` | Puerto en que corre la app | `8000` |
| `NAME_DB` | URL de conexión a la base de datos | `jdbc:h2:file:./data/devsu` |
| `USERNAME_DB` | Usuario de la base de datos | `user` |
| `PASSWORD_DB` | Contraseña de la base de datos | `password` |

> La base de datos H2 genera un archivo `devsu.mv.db` en `./data/` al iniciar.

---

## Ejecución local

### Con Maven

```bash
git clone https://github.com/<usuario>/devsu-demo-devops-java.git
cd devsu-demo-devops-java

mvn spring-boot:run
```

La app estará disponible en: `http://localhost:8000/api`  
Swagger UI: `http://localhost:8000/api/swagger-ui.html`

### Con Docker

**Opción 1 — Script automatizado:**

```bash
bash Deploy_Local.sh
```

**Opción 2 — Manual:**

```bash
docker build -t devsu-demo-devops-java .

docker run -d \
  -p 8000:8000 \
  --name app-java \
  -e PORT=8000 \
  -e NAME_DB=jdbc:h2:file:./data/devsu \
  -e USERNAME_DB=user \
  -e PASSWORD_DB=password \
  devsu-demo-devops-java
```

La app estará disponible en: `http://localhost:8000/api`

---

## API Endpoints

Base URL: `/api`

### POST /api/users — Crear usuario

```bash
curl -X POST http://localhost:8000/api/users \
  -H "Content-Type: application/json" \
  -d '{"dni": "12345678", "name": "Juan"}'
```

**Respuesta exitosa (201):**
```json
{ "id": 1, "dni": "12345678", "name": "Juan" }
```

**Error de validación (400):**
```json
{ "errors": ["DNI already exists"] }
```

---

### GET /api/users — Obtener todos los usuarios

```bash
curl http://localhost:8000/api/users
```

**Respuesta exitosa (200):**
```json
[{ "id": 1, "dni": "12345678", "name": "Juan" }]
```

---

### GET /api/users/{id} — Obtener usuario por ID

```bash
curl http://localhost:8000/api/users/1
```

**Respuesta exitosa (200):**
```json
{ "id": 1, "dni": "12345678", "name": "Juan" }
```

**No encontrado (404):**
```json
{ "errors": ["User not found: 1"] }
```

---

## Tests

```bash
# Ejecutar todos los tests
mvn clean test

# Ejecutar con reporte de cobertura (JaCoCo en target/site/jacoco/)
mvn clean verify

# Análisis estático (SpotBugs)
mvn spotbugs:check
```

Los tests cubren:
- `UserControllerTest` — tests de integración del controlador (MockMvc)
- `UserServiceTest` — tests unitarios del servicio
- `UserRepositoryTest` — tests del repositorio con H2

---

## Estructura del proyecto

```
devsu-demo-devops-java/
├── .github/
│   ├── k8s/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── ingress.yaml
│   │   └── hpa.yaml
│   └── workflows/
│       └── deploy_to_aws.yaml
├── src/
│   ├── main/
│   │   ├── java/devsu/devops/demo/
│   │   │   ├── config/
│   │   │   ├── controller/
│   │   │   ├── entity/
│   │   │   ├── exception/
│   │   │   ├── repository/
│   │   │   └── service/
│   │   └── resources/
│   │       ├── application.properties
│   │       └── data.sql
│   └── test/
├── terraform/
│   ├── modules/
│   │   ├── ecr/
│   │   │   ├── main.tf
│   │   │   ├── outputs.tf
│   │   │   └── variables.tf
│   │   ├── eks/
│   │   │   ├── main.tf
│   │   │   ├── outputs.tf
│   │   │   └── variables.tf
│   │   ├── iam/
│   │   │   ├── main.tf
│   │   │   ├── outputs.tf
│   │   │   └── variables.tf
│   │   └── vpc/
│   │       ├── main.tf
│   │       ├── outputs.tf
│   │       └── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   └── variables.tf
├── Dockerfile
├── Deploy_Local.sh
└── pom.xml
```

---

## CI/CD Pipeline

### Flujo del pipeline

```mermaid
flowchart TD
    PUSH([Push a main / PR]) --> CI

    subgraph CI["JOB 1 · Build, Test & Analyze"]
        C1[Code Build\nmvn compile] --> C2[Unit Tests\nmvn test]
        C2 --> C3[Code Coverage\nJaCoCo report]
        C3 --> C4[Static Code Analysis\nSpotBugs check]
        C4 --> C5[Upload artifacts\nJaCoCo + SpotBugs reports]
    end

    CI -->|solo en push a main| DOCKER

    subgraph DOCKER["JOB 2 · Docker Build & Push"]
        D1[Docker build] --> D2[Push to Amazon ECR]
        D2 --> D3[Vulnerability scan\nTrivy CRITICAL/HIGH]
    end

    DOCKER --> DEPLOY

    subgraph DEPLOY["JOB 3 · Deploy to EKS"]
        K1[Update kubeconfig] --> K2[Create/Update K8s Secret]
        K2 --> K3[Apply deployment.yaml\n2 réplicas]
        K3 --> K4[Apply service.yaml]
        K4 --> K5[Apply ingress.yaml\nALB + TLS]
        K5 --> K6[Apply hpa.yaml\nmin:1 max:3]
    end

    DEPLOY --> DONE([✓ Deployed])
```

### GitHub Secrets requeridos

**AWS:**

| Secret | Descripción |
|---|---|
| `AWS_REGION` | Región de AWS (ej: `us-east-1`) |
| `AWS_ACCOUNT_ID` | ID de la cuenta AWS |
| `AWS_EKS_CLUSTER` | Nombre del cluster EKS |
| `AWS_ROLE_ARN` | ARN del rol IAM para OIDC (generado por Terraform) |
| `ACM_CERT_ARN` | ARN del certificado SSL en ACM |
| `app_name_` | Nombre base del repositorio ECR |

**Aplicación:**

| Secret | Descripción |
|---|---|
| `APP_PORT` | Puerto de la app (`8000`) |
| `APP_NAME_DB` | URL de la base de datos |
| `APP_USERNAME_DB` | Usuario de la base de datos |
| `APP_PASSWORD_DB` | Contraseña de la base de datos |

---

## Kubernetes

Los manifiestos están en `.github/k8s/` y son parametrizados por el pipeline.

| Manifiesto | Descripción |
|---|---|
| `deployment.yaml` | Deployment con RollingUpdate, 2 réplicas, liveness/readiness probes |
| `service.yaml` | ClusterIP, expone el pod en puerto 80 → 8000 |
| `ingress.yaml` | ALB internet-facing con HTTPS redirect y certificado ACM |
| `hpa.yaml` | HPA CPU-based, min: 1, max: 3 réplicas al 70% CPU |

Las variables sensibles vienen del Secret `app-java-secret` en el namespace `ns-java`.

---

## Terraform (IaC)

La infraestructura en AWS está definida como código en el directorio `terraform/`.

### Recursos creados

| Recurso | Descripción |
|---|---|
| VPC | Red privada con subnets públicas y privadas en 2 AZs |
| Internet Gateway | Acceso a internet para subnets públicas |
| NAT Gateways | Salida a internet desde subnets privadas (nodos EKS) |
| EKS Cluster | Cluster Kubernetes 1.28 con endpoint público/privado |
| EKS Node Group | Managed node group con t3.medium (min:1, max:4) |
| ECR Repository | Registry privado con scan-on-push y lifecycle policy |
| IAM OIDC | Rol para que GitHub Actions autentique sin credenciales estáticas |

### Uso

```bash
cd terraform

# Inicializar providers
terraform init

# Revisar cambios
terraform plan -var="github_org=<tu-usuario-github>"

# Aplicar infraestructura
terraform apply -var="github_org=<tu-usuario-github>"

# Obtener valores de salida
terraform output
```

### Outputs principales

| Output | Descripción |
|---|---|
| `cluster_endpoint` | Endpoint del cluster EKS |
| `ecr_repository_url` | URL del repositorio ECR |
| `github_actions_role_arn` | ARN del rol IAM — configurar como `AWS_ROLE_ARN` en GitHub Secrets |

> **Nota:** El backend de Terraform usa estado local por defecto. Para producción, descomentar el bloque `backend "s3"` en `terraform/main.tf`.

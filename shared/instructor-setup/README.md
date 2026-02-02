# Instructor Setup: Shared IAM Model

Este directorio contiene scripts para configurar el modelo de IAM compartido para labs multi-tenant.

## Modelo de IAM Compartido

En lugar de crear un usuario IAM por estudiante, todos comparten un único usuario IAM con restricciones de seguridad:

```
┌───────────────────────────────────────────────────────────────────────────────┐
│                         SHARED IAM MODEL                                       │
├───────────────────────────────────────────────────────────────────────────────┤
│                                                                                │
│  IAM User: lab-students                                                       │
│  ├── Permissions Boundary (LabPermissionsBoundary)                            │
│  │   ├── Region restriction: us-east-1 only                                   │
│  │   ├── Service restriction: ElastiCache, EC2 (SG), CloudWatch               │
│  │   └── Deny: IAM, Billing, Organizations                                    │
│  │                                                                             │
│  └── Identity Policy (LabStudentPolicy)                                       │
│      ├── ElastiCache: Full CRUD                                               │
│      ├── EC2: Security Groups only                                            │
│      └── CloudWatch: Read metrics                                             │
│                                                                                │
│  Students receive:                                                            │
│  • Same AWS credentials (Access Key + Secret)                                 │
│  • Unique Session ID (student01, student02, ...)                              │
│  • Resource isolation via naming convention                                    │
│                                                                                │
└───────────────────────────────────────────────────────────────────────────────┘
```

## Cuándo Usar Este Modelo

| Escenario | Modelo Recomendado |
|-----------|-------------------|
| < 10 estudiantes, acceso IAM admin | Individual |
| > 10 estudiantes, simplificar distribución | **Shared** |
| Bootcamp/workshop corto (1-5 días) | **Shared** |
| Curso largo con proyectos persistentes | Individual |
| Restricción estricta de región | **Shared** |

## Setup (Una Vez)

```bash
# 1. Configurar región del lab (opcional, default: us-east-1)
export LAB_REGION="us-east-1"

# 2. Ejecutar setup (requiere IAM admin)
./setup-shared-user.sh

# 3. Resultado: credentials-lab-students.txt
```

## Distribución a Estudiantes

Después de ejecutar el setup, proporciona a cada estudiante:

### 1. Credenciales (desde credentials-lab-students.txt)

```bash
export AWS_ACCESS_KEY_ID="AKIA..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_DEFAULT_REGION="us-east-1"
```

### 2. Session ID Único

| Estudiante | Session ID |
|------------|------------|
| Juan Pérez | student01 |
| María García | student02 |
| Carlos López | student03 |
| ... | ... |

### 3. Instrucciones

> "Configura las credenciales AWS proporcionadas. Cuando ejecutes el bootstrap,
> ingresa tu Session ID asignado. Todos tus recursos tendrán este ID en el nombre."

## Flujo del Estudiante

```bash
# 1. Configurar credenciales
export AWS_ACCESS_KEY_ID="AKIA..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_DEFAULT_REGION="us-east-1"

# 2. Ejecutar bootstrap
cd labs/redis/RD-01-clickops
./scripts/multi-tenant-bootstrap.sh
# Ingresa: student01

# 3. Verificar configuración
source .lab-config
echo $UNIQUE_ID  # lab-9012-student01
```

## Restricciones de Seguridad

### Permitido

- ElastiCache: Crear, modificar, eliminar clusters
- EC2: Crear/eliminar Security Groups
- CloudWatch: Leer métricas
- STS: GetCallerIdentity

### Denegado

- IAM: Todas las modificaciones
- Billing/Cost Explorer
- Organizations
- VPC/Subnet: Crear/eliminar
- Recursos fuera de la región configurada

## Monitoreo

Durante el bootcamp, monitorea el uso:

```bash
# Ver recursos creados por estudiantes
aws elasticache describe-cache-clusters \
    --query 'CacheClusters[*].{ID:CacheClusterId,Status:CacheClusterStatus}' \
    --output table

# Ver eventos recientes
aws elasticache describe-events --duration 60
```

## Cleanup Post-Bootcamp

```bash
# 1. Eliminar recursos de estudiantes (si quedan)
aws elasticache describe-cache-clusters \
    --query 'CacheClusters[?starts_with(CacheClusterId, `lab-`)].CacheClusterId' \
    --output text | xargs -I {} aws elasticache delete-cache-cluster --cache-cluster-id {}

# 2. Eliminar usuario IAM y políticas
./cleanup-shared-user.sh

# 3. Verificar
aws iam get-user --user-name lab-students  # Debe dar error
```

## Troubleshooting

### "Access Denied" al crear cluster

**Causa:** Región incorrecta

**Solución:**
```bash
export AWS_DEFAULT_REGION="us-east-1"
```

### "ResourceLimitExceeded"

**Causa:** Cuenta al límite de recursos

**Solución:**
1. Verificar cuota: `aws service-quotas get-service-quota --service-code elasticache --quota-code L-8C2E5B50`
2. Limpiar recursos no usados
3. Solicitar aumento de cuota

### Estudiantes ven recursos de otros

**Causa:** Session ID duplicado

**Solución:** Verificar que cada estudiante tenga Session ID único

## Archivos

| Archivo | Propósito |
|---------|-----------|
| `setup-shared-user.sh` | Crea usuario IAM y políticas |
| `cleanup-shared-user.sh` | Elimina todo |
| `credentials-lab-students.txt` | Credenciales (generado) |

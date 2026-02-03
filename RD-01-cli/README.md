# Introducción a Redis (CLI Lab)

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/aws-mc-gs/microbootcamp-elasticache?quickstart=1&devcontainer_path=.devcontainer/devcontainer.json)

**ID del Modulo**: RD-01
**Tipo Diataxis**: explanation
**Nivel Tecnico**: 100
**Dificultad**: beginner
**Duracion Estimada**: 120 minutos
**Enfoque**: CLI (AWS CLI)

---

## 1. Objetivo

Al completar este laboratorio, seras capaz de:

- Explicar qué es Redis y sus casos de uso principales
- Describir la arquitectura de Redis (single-threaded, persistencia, replicación)
- Explorar ElastiCache usando AWS CLI para entender las opciones disponibles

**Audiencia**: DBA Cloud / Consultor SysOps Cloud / Líder de Operaciones Cloud en Servicios Financieros / Banca / Telecomunicaciones

**Nota**: Este laboratorio utiliza el enfoque CLI, ejecutando comandos AWS CLI en la terminal para explorar y crear recursos Redis.

---

## 2. Conceptos Clave

Antes de comenzar, asegurate de entender estos conceptos fundamentales:

### Concepto 1: Redis In-Memory

**Redis** (REmote DIctionary Server) es un almacén de estructuras de datos en memoria que ofrece latencias de sub-milisegundos. A diferencia de bases de datos tradicionales que leen de disco, Redis mantiene todos los datos en RAM, lo que permite **500,000+ operaciones por segundo**.

### Concepto 2: Arquitectura Single-Threaded

Redis usa un solo hilo para procesar comandos, lo cual parece contraintuitivo pero elimina la necesidad de locks y sincronización. Combinado con I/O multiplexing (epoll/kqueue), logra alto throughput sin overhead de context switching.

### Concepto 3: Persistencia Dual (RDB + AOF)

Redis no es "solo un caché" - ofrece dos mecanismos de persistencia:
- **RDB**: Snapshots periódicos del estado completo
- **AOF**: Log append-only de cada operación

En producción se usan ambos para balancear rendimiento y durabilidad.

> **Nota de Compliance**: Para servicios financieros, considera que los datos en Redis deben cumplir con PCI-DSS si contienen información de tarjetahabientes. AWS ElastiCache ofrece encryption at-rest y in-transit. Para data residency en México, usa la región us-east-1.

---

## 3. Contexto

### Escenario del Mundo Real

Es fin de quincena y millones de usuarios abren la app del banco para consultar su saldo. Cada consulta genera un query a la base de datos SQL Server. El servidor se satura, las consultas tardan 3-5 segundos, los usuarios se frustran.

**Solución**: Implementar una capa de caché con Redis para servir consultas frecuentes (saldos, últimos movimientos) en milisegundos, reduciendo la carga en la base de datos primaria en un 90%.

### Arquitectura

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ARQUITECTURA CON REDIS CACHE                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   Usuario ──► App Server ──► ¿Dato en Redis? ──► SÍ ──► Retorna (<1ms) │
│                                    │                                    │
│                                    ▼ NO                                 │
│                              SQL Server (200ms)                         │
│                                    │                                    │
│                                    ▼                                    │
│                              Guarda en Redis                            │
│                              con TTL=60s                                │
│                                    │                                    │
│                                    ▼                                    │
│                              Retorna al usuario                         │
│                                                                         │
│   Resultado: 95% de requests servidos en <1ms                           │
└─────────────────────────────────────────────────────────────────────────┘
```

### Prerrequisitos

- AWS CLI v2 instalado y configurado
- Credenciales AWS con permisos de ElastiCache
- jq instalado para procesamiento de JSON
- Familiaridad con comandos bash

### Verificar Prerrequisitos

```bash
# Verificar AWS CLI
aws --version

# Verificar credenciales
aws sts get-caller-identity

# Verificar jq
jq --version
```

---

## 4. Ejemplo Trabajado (CLI)

Antes de tu tarea, veamos cómo explorar ElastiCache con AWS CLI.

### Paso 1: Explorar engines disponibles

```bash
# Ver versiones de Redis disponibles en ElastiCache
aws elasticache describe-cache-engine-versions \
    --engine redis \
    --query 'CacheEngineVersions[*].[EngineVersion,CacheEngineDescription]' \
    --output table
```

**Output esperado**:
```
----------------------------------------------
|       DescribeCacheEngineVersions          |
+----------+---------------------------------+
|  7.1.0   |  Redis 7.1.0                    |
|  7.0.7   |  Redis 7.0.7                    |
|  6.2.6   |  Redis 6.2.6                    |
+----------+---------------------------------+
```

### Paso 2: Ver tipos de nodo disponibles

```bash
# Listar tipos de nodo para Redis
aws elasticache describe-reserved-cache-nodes-offerings \
    --product-description redis \
    --query 'ReservedCacheNodesOfferings[?contains(CacheNodeType, `t3`)].{Type:CacheNodeType,Duration:Duration}' \
    --output table
```

### Paso 3: Verificar clusters existentes

```bash
# Listar clusters Redis existentes (probablemente vacío)
aws elasticache describe-cache-clusters \
    --query 'CacheClusters[?Engine==`redis`].{ID:CacheClusterId,Status:CacheClusterStatus,NodeType:CacheNodeType}' \
    --output table
```

**Resultado esperado**: Tabla vacía o con clusters existentes

---

## 5. Tu Tarea

Ahora es tu turno. Completa los scripts en `commands/` siguiendo las instrucciones.

### Estructura de Comandos

```
commands/
├── 01_setup.sh           # Verificar prerrequisitos
├── 02_create_cluster.sh  # Crear el cluster (TU TAREA)
├── 04_verify.sh          # Verificar resultado
└── cleanup.sh            # Limpieza de recursos
```

### Instrucciones

1. Ejecuta `./commands/01_setup.sh` para verificar el ambiente
2. Edita `commands/02_create_cluster.sh` y completa los TODOs
3. Ejecuta tu script para crear el cluster
4. Verifica con `./commands/04_verify.sh`

### Paso 1: Setup

```bash
cd commands
./01_setup.sh
```

### Paso 2: Tu Implementacion

Edita `commands/02_create_cluster.sh` y completa los comandos marcados con `# TODO:`.

El script debe:
1. Crear un cluster ElastiCache con Redis
2. Esperar a que esté disponible

**Variables ya definidas**:
```bash
CLUSTER_ID="RD-01-cluster"
ENGINE="redis"
NODE_TYPE="cache.t3.micro"
NUM_NODES=1
```

### Paso 3: Verificacion

```bash
./04_verify.sh
```

### Validacion

Ejecuta la validacion completa:

```bash
cd ..
./validate.sh
```

### Necesitas Ayuda?

Consulta los hints en orden progresivo:

1. [Hint 1: Nudge](hints/hint_1_nudge.md) - Pista sutil
2. [Hint 2: Direction](hints/hint_2_direction.md) - Direccion general
3. [Hint 3: Concept](hints/hint_3_concept.md) - Concepto clave
4. [Hint 4: Strategy](hints/hint_4_strategy.md) - Estrategia de solucion
5. [Hint 5: Walkthrough](hints/hint_5_walkthrough.md) - Solucion con comandos completos

---

## 6. Verificación de Comprensión

Después de completar el lab, deberías poder responder:

- [ ] ¿Qué versiones de Redis están disponibles en ElastiCache?
- [ ] ¿Cuál es el tipo de nodo más pequeño para desarrollo?
- [ ] ¿Qué comando usas para esperar que un cluster esté listo?
- [ ] ¿Por qué Redis puede ser tan rápido con un solo hilo?
- [ ] ¿Cuál es la diferencia entre RDB y AOF?

---

## Criterios de Exito

Tus scripts deben:

- [ ] Ejecutarse sin errores (`./validate.sh` pasa)
- [ ] Crear el cluster con ID `RD-01-cluster`
- [ ] Usar el tipo de nodo `cache.t3.micro`
- [ ] Incluir el comando wait para disponibilidad

---

## Comandos de Referencia

```bash
# Listar clusters existentes
aws elasticache describe-cache-clusters

# Ver ayuda de create-cache-cluster
aws elasticache create-cache-cluster help

# Esperar disponibilidad (bloquea hasta que esté listo)
aws elasticache wait cache-cluster-available --cache-cluster-id CLUSTER_ID

# Eliminar cluster
aws elasticache delete-cache-cluster --cache-cluster-id CLUSTER_ID
```

---

## Limpieza

Al terminar, elimina los recursos creados para evitar costos:

```bash
./commands/cleanup.sh
```

---

## Recursos Adicionales

- [AWS CLI ElastiCache Reference](https://awscli.amazonaws.com/v2/documentation/api/latest/reference/elasticache/index.html)
- [AWS CLI Cheat Sheet](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-welcome.html)
- [ElastiCache Best Practices](https://docs.aws.amazon.com/AmazonElastiCache/latest/red-ug/best-practices.html)

---

*Lab generado por Knowledge Engine v2 - Enfoque CLI*

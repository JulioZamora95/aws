# Introducción a Redis (CLI Lab)

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/{{REPO_URL}}?quickstart=1&devcontainer_path=.devcontainer/devcontainer.json)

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
- Comparar Redis con bases de datos tradicionales y otros sistemas de caché

**Audiencia**: DBA Cloud / Consultor SysOps Cloud / Líder de Operaciones Cloud en Servicios Financieros / Banca / Telecomunicaciones

**Nota**: Este laboratorio utiliza el enfoque CLI, ejecutando comandos AWS CLI en la terminal.

---

## 2. Conceptos Clave

Antes de comenzar, asegurate de entender estos conceptos fundamentales:

### Concepto 1: [PLACEHOLDER]
[Explicacion breve del primer concepto clave]

### Concepto 2: [PLACEHOLDER]
[Explicacion breve del segundo concepto clave]

### Concepto 3: [PLACEHOLDER]
[Explicacion breve del tercer concepto clave]

> **Nota de Compliance**: PCI-DSS awareness, Data residency (Mexico - us-east-1 or local)

---

## 3. Contexto

### Escenario del Mundo Real

[Descripcion del escenario empresarial que motiva este laboratorio]

### Arquitectura

```
[Diagrama ASCII o referencia a diagrama]
```

### Prerrequisitos

- AWS CLI v2 instalado y configurado
- Credenciales AWS con permisos necesarios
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

Antes de tu tarea, veamos un ejemplo similar usando AWS CLI.

### Paso 1: [Primer paso del ejemplo]

```bash
# COMENTARIO: Explicacion de lo que hace este comando
aws elasticache describe-cache-clusters \
    --show-cache-node-info \
    --output json
```

**Output esperado**:
```json
{
    "CacheClusters": [...]
}
```

### Paso 2: [Segundo paso del ejemplo]

```bash
# COMENTARIO: Por que usamos estos parametros
aws elasticache create-cache-cluster \
    --cache-cluster-id example-cluster \
    --engine redis \
    --cache-node-type cache.t3.micro \
    --num-cache-nodes 1
```

### Paso 3: [Tercer paso del ejemplo]

```bash
# COMENTARIO: Verificar el resultado
aws elasticache describe-cache-clusters \
    --cache-cluster-id example-cluster \
    --query 'CacheClusters[0].CacheClusterStatus'
```

**Resultado esperado**: `"available"`

---

## 5. Tu Tarea

Ahora es tu turno. Completa los scripts en `commands/` siguiendo las instrucciones.

### Estructura de Comandos

```
commands/
├── 01_setup.sh           # Configuracion inicial
├── 02_create_cluster.sh  # Crear el cluster (TU TAREA)
├── 03_configure.sh       # Configurar opciones
├── 04_verify.sh          # Verificar resultado
└── cleanup.sh            # Limpieza de recursos
```

### Instrucciones

1. Abre el archivo `commands/02_create_cluster.sh`
2. Completa los comandos marcados con `# TODO:`
3. Ejecuta los scripts en orden

### Paso 1: Setup

```bash
./commands/01_setup.sh
```

### Paso 2: Tu Implementacion

Edita `commands/02_create_cluster.sh` y completa:

```bash
#!/bin/bash
# 02_create_cluster.sh - Crear cluster ElastiCache
# TODO: Completa este script

# Variables de entorno
CLUSTER_ID="RD-01-cluster"
ENGINE="redis"
NODE_TYPE="cache.t3.micro"

# TODO: Escribe el comando aws elasticache create-cache-cluster
# Hint: Usa las variables definidas arriba

# TODO: Espera a que el cluster este disponible
# Hint: aws elasticache wait cache-cluster-available
```

### Paso 3: Verificacion

```bash
./commands/04_verify.sh
```

### Validacion

Ejecuta la validacion completa:

```bash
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

## Criterios de Exito

Tus scripts deben:

- [ ] Ejecutarse sin errores (`./validate.sh` pasa)
- [ ] Crear recursos con la configuracion correcta
- [ ] Incluir manejo de errores basico
- [ ] Usar variables en lugar de valores hardcodeados

---

## Comandos de Referencia

```bash
# Listar clusters
aws elasticache describe-cache-clusters

# Crear cluster
aws elasticache create-cache-cluster --help

# Esperar disponibilidad
aws elasticache wait cache-cluster-available --cache-cluster-id CLUSTER_ID

# Eliminar cluster
aws elasticache delete-cache-cluster --cache-cluster-id CLUSTER_ID
```

---

## Limpieza

Al terminar, elimina los recursos creados:

```bash
./commands/cleanup.sh
```

---

## Recursos Adicionales

- [AWS CLI ElastiCache Reference](https://awscli.amazonaws.com/v2/documentation/api/latest/reference/elasticache/index.html)
- [AWS CLI Cheat Sheet](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-welcome.html)
- [Guia de mejores practicas]({{BEST_PRACTICES_URL}})

---

*Lab generado por Knowledge Engine v2 - Enfoque CLI*

# Introducción a Redis (ClickOps Lab)

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/aws-mc-gs/microbootcamp-elasticache?quickstart=1&devcontainer_path=.devcontainer/devcontainer.json)

**ID del Modulo**: RD-01
**Tipo Diataxis**: explanation
**Nivel Tecnico**: 100
**Dificultad**: beginner
**Duracion Estimada**: 120 minutos
**Enfoque**: ClickOps (Consola AWS)

---

## 1. Objetivo

Al completar este laboratorio, seras capaz de:

- Explicar qué es Redis y sus casos de uso principales
- Describir la arquitectura de Redis (single-threaded, persistencia, replicación)
- Comparar Redis con bases de datos tradicionales y otros sistemas de caché

**Audiencia**: DBA Cloud / Consultor SysOps Cloud / Líder de Operaciones Cloud en Servicios Financieros / Banca / Telecomunicaciones

**Nota**: Este laboratorio utiliza el enfoque ClickOps, guiandote paso a paso a traves de la consola AWS con capturas de pantalla para explorar el servicio ElastiCache y entender Redis.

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

> **Nota de Compliance**: Para servicios financieros, considera que los datos en Redis deben cumplir con PCI-DSS si contienen información de tarjetahabientes. AWS ElastiCache ofrece encryption at-rest y in-transit. Para data residency en México, usa la región us-east-1 o considera las opciones de localización disponibles.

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

- Cuenta AWS con permisos de administrador
- Navegador web moderno (Chrome/Firefox recomendado)
- Conocimiento basico de navegacion en AWS Console

---

## 4. Ejemplo Trabajado (Visual)

En este laboratorio exploratorio, navegaremos por la consola AWS ElastiCache para entender las opciones disponibles para Redis.

### Paso 1: Acceder al servicio ElastiCache

![Acceder a ElastiCache](screenshots/example_step_1.png)

**Que hacer**: Buscar "ElastiCache" en la barra de búsqueda de AWS Console
**Donde**: AWS Console > Barra de búsqueda superior > "ElastiCache"

### Paso 2: Explorar el Dashboard de ElastiCache

![Dashboard ElastiCache](screenshots/example_step_2.png)

**Que hacer**: Observar el dashboard principal que muestra clusters Redis y Memcached
**Donde**: ElastiCache > Dashboard

Notar las secciones:
- **Redis clusters**: Clusters con replicación y persistencia
- **Memcached clusters**: Clusters de caché simple
- **Global datastores**: Replicación cross-region

### Paso 3: Ver opciones de creación de cluster

![Opciones de cluster](screenshots/example_step_3.png)

**Que hacer**: Hacer clic en "Create" para ver las opciones de configuración
**Resultado esperado**: Ver las opciones de "Design your own cache" y "Easy create"

---

## 5. Tu Tarea

Ahora explorarás las características de Redis en la consola AWS para responder las preguntas de verificación.

### Paso 1: Navegar a ElastiCache

1. Inicia sesión en **AWS Console**
2. Busca **ElastiCache** en la barra de búsqueda
3. Haz clic en el servicio **Amazon ElastiCache**

![Navegar a ElastiCache](screenshots/task_step_1.png)

| Acción | Resultado Esperado |
|--------|-------------------|
| Buscar "ElastiCache" | Ver el servicio en resultados |
| Click en ElastiCache | Ver dashboard del servicio |

### Paso 2: Explorar opciones de Redis

1. En el panel izquierdo, haz clic en **Redis clusters**
2. Haz clic en **Create Redis cluster**
3. Selecciona **Design your own cache** para ver todas las opciones

![Explorar opciones Redis](screenshots/task_step_2.png)

Observa y anota:
- Modos de cluster disponibles (Cluster mode enabled/disabled)
- Tipos de nodo disponibles (cache.t3.micro, cache.r6g.large, etc.)
- Opciones de replicación (Multi-AZ, número de réplicas)

### Paso 3: Examinar configuración de persistencia

1. En la configuración del cluster, busca la sección **Backup**
2. Observa las opciones de backup automático (RDB snapshots)
3. Nota la opción de "Enable automatic backups"

![Configuración de persistencia](screenshots/task_step_3.png)

Preguntas a responder:
- ¿Cuántos días de retención están disponibles?
- ¿Cuál es la ventana de backup por defecto?
- ¿Qué pasa si deshabilitas backups?

### Validacion Visual

Compara tu exploración con esta captura de referencia:

![Resultado esperado](screenshots/expected_result.png)

### Necesitas Ayuda?

Consulta los hints en orden progresivo:

1. [Hint 1: Nudge](hints/hint_1_nudge.md) - Pista sutil
2. [Hint 2: Direction](hints/hint_2_direction.md) - Direccion general
3. [Hint 3: Concept](hints/hint_3_concept.md) - Concepto clave
4. [Hint 4: Strategy](hints/hint_4_strategy.md) - Estrategia de solucion
5. [Hint 5: Walkthrough](hints/hint_5_walkthrough.md) - Solucion visual completa

---

## 6. Verificación de Comprensión

Después de explorar la consola, deberías poder responder:

- [ ] ¿Qué diferencia hay entre "Cluster mode enabled" y "disabled"?
- [ ] ¿Qué tipo de nodo usarías para desarrollo (bajo costo)?
- [ ] ¿Cómo se configura Multi-AZ para alta disponibilidad?
- [ ] ¿Por qué Redis puede ser tan rápido con un solo hilo?
- [ ] ¿Cuál es la diferencia entre RDB y AOF?

---

## Criterios de Exito

Tu exploración debe:

- [ ] Identificar las opciones de cluster mode (enabled/disabled)
- [ ] Encontrar al menos 3 tipos de nodo diferentes
- [ ] Localizar las opciones de persistencia y backup
- [ ] Entender la diferencia entre Redis OSS y Valkey

---

## Recursos Adicionales

- [Documentación oficial de AWS ElastiCache](https://docs.aws.amazon.com/elasticache/)
- [Redis Documentation - Data Types](https://redis.io/docs/data-types/)
- [AWS ElastiCache Best Practices](https://docs.aws.amazon.com/AmazonElastiCache/latest/red-ug/best-practices.html)

---

*Lab generado por Knowledge Engine v2 - Enfoque ClickOps*

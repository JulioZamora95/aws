# Introducción a Redis (ClickOps Lab)

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/{{REPO_URL}}?quickstart=1&devcontainer_path=.devcontainer/devcontainer.json)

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

**Nota**: Este laboratorio utiliza el enfoque ClickOps, guiandote paso a paso a traves de la consola AWS con capturas de pantalla.

---

## 2. Conceptos Clave

Antes de comenzar, asegurate de entender estos conceptos fundamentales:

### Concepto 1: Almacenamiento en memoria
Redis almacena datos directamente en RAM, proporcionando latencias de microsegundos para operaciones de lectura y escritura.

### Concepto 2: Estructuras de datos Redis
Redis soporta estructuras como strings, hashes, lists, sets y sorted sets, permitiendo modelar datos complejos de forma eficiente.

### Concepto 3: Persistencia y replicacion
Redis ofrece opciones de persistencia (RDB, AOF) y replicacion maestro-replica para garantizar durabilidad y alta disponibilidad.

> **Nota de Compliance**: PCI-DSS awareness, Data residency (Mexico - us-east-1 or local)

---

## 3. Contexto

### Escenario del Mundo Real

Como DBA Cloud / Consultor SysOps Cloud / Líder de Operaciones Cloud en Servicios Financieros / Banca / Telecomunicaciones, enfrentas el desafio de mejorar el rendimiento de aplicaciones criticas que consultan frecuentemente la base de datos.
Los tiempos de respuesta actuales afectan la experiencia del usuario y la eficiencia operativa.
Implementar Redis como capa de cache reducira la latencia de consultas frecuentes de segundos a milisegundos,
mejorando significativamente el rendimiento del sistema.

### Arquitectura

```

+-------------+     +------------------+     +----------+
| Application | --> | ElastiCache      | --> | Database |
|   Server    |     | (Redis Cluster)  |     | (RDS)    |
+-------------+     +------------------+     +----------+
       |                    |
       |    Cache Hit       |
       +<-------------------+

```

### Prerrequisitos

- Cuenta AWS con permisos de administrador
- Navegador web moderno (Chrome/Firefox recomendado)
- Conocimiento basico de navegacion en AWS Console

---

## 4. Ejemplo Trabajado (Visual)

Antes de tu tarea, veamos un ejemplo similar con capturas de pantalla.

### Paso 1: Acceder al panel de ElastiCache

![Paso 1](screenshots/example_step_1.png)

**Que hacer**: Inicia sesion en la consola de AWS y navega al servicio ElastiCache
**Donde**: AWS Console > Services > ElastiCache

### Paso 2: Navegar a la lista de caches Redis

![Paso 2](screenshots/example_step_2.png)

**Que hacer**: Haz clic en 'Redis OSS' en el menu lateral para ver los caches existentes
**Donde**: ElastiCache > Recursos > Caches de Redis OSS

### Paso 3: Explorar opciones de configuracion

![Paso 3](screenshots/example_step_3.png)

**Que hacer**: Revisa las opciones de configuracion disponibles para crear un nuevo cache
**Resultado esperado**: El panel principal de ElastiCache mostrando opciones para Redis y Memcached

---

## 5. Tu Tarea

Ahora es tu turno. Sigue las instrucciones visuales para completar el ejercicio.

### Paso 1: Explorar el dashboard de ElastiCache

1. Navega a **AWS Console > ElastiCache**
2. Haz clic en **Caches de Redis OSS**
3. Completa los campos segun la imagen:

![Tarea Paso 1](screenshots/task_step_1.png)

| Campo | Valor |
|-------|-------|
| Nombre | `RD-01-cluster` |
| Tipo | cache.t3.micro |

### Paso 2: Identificar componentes de Redis

1. Observa en la captura donde se encuentra el boton de creacion
2. Compara tu pantalla con la imagen para verificar la navegacion correcta

![Tarea Paso 2](screenshots/task_step_2.png)

### Paso 3: Revisar opciones de creacion de cache

1. Identifica los campos resaltados en la captura de pantalla
2. Verifica el resultado comparando con la imagen:

![Tarea Paso 3](screenshots/task_step_3.png)

### Validacion Visual

Compara tu resultado con esta captura de pantalla final:

![Resultado esperado](screenshots/expected_result.png)

### Necesitas Ayuda?

Consulta los hints en orden progresivo:

1. [Hint 1: Nudge](hints/hint_1_nudge.md) - Pista sutil
2. [Hint 2: Direction](hints/hint_2_direction.md) - Direccion general
3. [Hint 3: Concept](hints/hint_3_concept.md) - Concepto clave
4. [Hint 4: Strategy](hints/hint_4_strategy.md) - Estrategia de solucion
5. [Hint 5: Walkthrough](hints/hint_5_walkthrough.md) - Solucion visual completa

---

## Criterios de Exito

Tu configuracion debe:

- [ ] Mostrar el servicio en estado "Available"
- [ ] Tener la configuracion correcta segun las instrucciones
- [ ] Pasar la validacion visual comparando con screenshots esperados

---

## Recursos Adicionales

- [Documentacion oficial de AWS ElastiCache](https://docs.aws.amazon.com/elasticache/)
- [Tutorial visual de AWS Console](https://aws.amazon.com/getting-started/)
- [Guia de mejores practicas]({{BEST_PRACTICES_URL}})

---

*Lab generado por Knowledge Engine v2 - Enfoque ClickOps*

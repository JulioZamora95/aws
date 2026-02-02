# AWS ElastiCache Labs

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/grupo-salinas/aws-elasticache-labs?quickstart=1)

Laboratorios prácticos para el MicroBootcamp: Implementación de Redis y Memcached en AWS.

## Estructura

```
labs/
├── redis/           # 10 laboratorios de Redis (RD-01 a RD-10)
│   ├── RD-01/       # Introducción a Redis
│   ├── RD-02/       # Servicios AWS para Redis
│   ├── RD-03/       # Configuración de Clusters
│   ├── RD-04/       # Gestión de Datos y Cachés
│   ├── RD-05/       # Optimizaciones Avanzadas
│   ├── RD-06/       # Seguridad en AWS
│   ├── RD-07/       # Monitorización y Logging
│   ├── RD-08/       # Ajustes Continuos
│   ├── RD-09/       # Escalabilidad
│   └── RD-10/       # Capstone Project
│
└── memcached/       # 10 laboratorios de Memcached (MC-01 a MC-10)
    ├── MC-01/       # Introducción a Memcached
    ├── MC-02/       # Servicios AWS para Memcached
    ├── MC-03/       # Configuración de Clusters
    ├── MC-04/       # Gestión de Memoria
    ├── MC-05/       # Optimizaciones Avanzadas
    ├── MC-06/       # Seguridad en AWS
    ├── MC-07/       # Monitorización y Logging
    ├── MC-08/       # Ajustes Continuos
    ├── MC-09/       # Escalabilidad
    └── MC-10/       # Capstone Project
```

## Cada Laboratorio Incluye

| Archivo/Carpeta | Descripción |
|-----------------|-------------|
| `README.md` | Instrucciones con estructura CLT (5 secciones) |
| `src/main.py` | Código inicial con TODOs para completar |
| `tests/` | Suite de tests con pytest |
| `hints/` | Sistema de hints progresivos (5 niveles) |
| `.devcontainer/` | Configuración para GitHub Codespaces |
| `coder/` | Template Terraform para Coder.com |
| `validate.sh` | Script de validación local |

## Cómo Usar

### Opción 1: GitHub Codespaces (Recomendado)

1. Click en "Open in Codespaces" en el README del lab
2. Espera a que el entorno se configure
3. Completa los TODOs en `src/main.py`
4. Ejecuta tests: `pytest tests/ -v`
5. Valida: `./validate.sh`

### Opción 2: Local con Docker

```bash
cd labs/redis/RD-04
docker-compose up -d
pip install -r requirements.txt
pytest tests/ -v
```

### Opción 3: Coder.com

```bash
cd labs/redis/RD-04/coder
coder templates push rd-04-lab
coder create --template rd-04-lab my-workspace
```

## Sistema de Hints

Cada lab tiene 5 niveles de ayuda progresiva:

| Nivel | Nombre | Propósito |
|-------|--------|-----------|
| 1 | Nudge | Recordatorio sutil |
| 2 | Direction | Dirección general |
| 3 | Concept | Concepto clave |
| 4 | Strategy | Pseudocódigo |
| 5 | Walkthrough | Solución completa |

## Rúbrica de Evaluación (100 puntos)

| Categoría | Puntos | Criterios |
|-----------|--------|-----------|
| README Structure | 20 | 5 secciones CLT, badge, alineación con persona |
| Worked Example | 15 | Completo, anotado, diferente de la tarea |
| Starter Code | 15 | Compila, TODOs claros, hints proporcionados |
| Tests | 20 | Cobertura >80%, mocks funcionan, edge cases |
| Hint Chain | 15 | 5 niveles, progresivos, solución en L5 |
| Devcontainer | 10 | JSON válido, herramientas requeridas |
| Facilitator Guide | 5 | Objetivos, problemas comunes |

## Perfil del Estudiante

- **Rol:** DBA Cloud / Consultor SysOps
- **Industria:** Servicios Financieros / Banca
- **Experiencia:** 5-15 años en TI, 2-5 años en cloud
- **Requisitos:** PCI-DSS compliance, 99.99% disponibilidad
- **Objetivo:** Latencia de cache < 1ms

## Requisitos Técnicos

- Python 3.9+
- Docker (para labs locales)
- AWS CLI configurado (para labs con ElastiCache real)
- Git

## Licencia

Uso interno - Grupo Salinas Training Program

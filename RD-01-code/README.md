# Introducción a Redis (Code Lab)

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/aws-mc-gs/microbootcamp-elasticache?quickstart=1&devcontainer_path=.devcontainer/devcontainer.json)

**ID del Modulo**: RD-01
**Tipo Diataxis**: explanation
**Nivel Tecnico**: 100
**Dificultad**: beginner
**Duracion Estimada**: 120 minutos
**Enfoque**: Code (Python + pytest)

---

## 1. Objetivo

Al completar este laboratorio, seras capaz de:

- Explicar qué es Redis y sus casos de uso principales
- Interactuar con Redis usando Python (redis-py)
- Demostrar las estructuras de datos fundamentales de Redis

**Audiencia**: DBA Cloud / Consultor SysOps Cloud / Líder de Operaciones Cloud en Servicios Financieros / Banca / Telecomunicaciones

**Nota**: Este laboratorio utiliza el enfoque Code, escribiendo código Python con pruebas pytest que validan tu comprensión.

---

## 2. Conceptos Clave

Antes de comenzar, asegurate de entender estos conceptos fundamentales:

### Concepto 1: Redis In-Memory

**Redis** (REmote DIctionary Server) es un almacén de estructuras de datos en memoria que ofrece latencias de sub-milisegundos. A diferencia de bases de datos tradicionales que leen de disco, Redis mantiene todos los datos en RAM, permitiendo **500,000+ operaciones por segundo**.

### Concepto 2: Estructuras de Datos

Redis no es solo key-value. Ofrece 5 estructuras fundamentales:

| Tipo | Descripción | Caso de Uso |
|------|-------------|-------------|
| **Strings** | Valores simples (texto, números, binario) | Saldos, contadores |
| **Lists** | Secuencias ordenadas por inserción | Historial de transacciones |
| **Sets** | Colecciones de elementos únicos | Cuentas de un usuario |
| **Hashes** | Mapas campo-valor (como objetos) | Perfil de cliente |
| **Sorted Sets** | Sets ordenados por score numérico | Rankings |

### Concepto 3: Comandos Atómicos

Todas las operaciones Redis son atómicas - no hay condiciones de carrera. Esto es crítico para:
- Contadores (INCR/DECR)
- Rate limiting
- Locks distribuidos

> **Nota de Compliance**: Este lab usa LocalStack para simular ElastiCache localmente. No se crean recursos reales en AWS.

---

## 3. Contexto

### Escenario del Mundo Real

Tu equipo de desarrollo necesita implementar un sistema de caché para la aplicación bancaria. Antes de desplegar en producción, quieren validar que entienden cómo funcionan las estructuras de datos de Redis.

**Tu tarea**: Escribir código Python que demuestre el uso correcto de cada tipo de dato Redis.

### Arquitectura de Testing

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ARQUITECTURA DEL LAB                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   Tu Código Python                                                      │
│         │                                                               │
│         ▼                                                               │
│   redis-py client ──────► Redis (LocalStack/Docker)                    │
│         │                                                               │
│         ▼                                                               │
│   pytest tests ──────► Validación automática                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Prerrequisitos

- Python 3.9+
- pip instalado
- Docker instalado (para LocalStack)

### Setup del Ambiente

```bash
# Instalar dependencias
pip install -r requirements.txt

# Iniciar Redis local (Docker)
docker run -d --name redis-lab -p 6379:6379 redis:7-alpine

# Verificar conexión
python -c "import redis; r = redis.Redis(); print(r.ping())"
```

---

## 4. Ejemplo Trabajado (Code)

Antes de tu tarea, veamos ejemplos de cada estructura de datos.

### Ejemplo: Strings

```python
import redis

r = redis.Redis(host='localhost', port=6379, decode_responses=True)

# SET y GET básico
r.set('saldo:cliente:123', 5000)
saldo = r.get('saldo:cliente:123')
print(f"Saldo: {saldo}")  # Output: Saldo: 5000

# INCR atómico (perfecto para contadores)
r.incr('saldo:cliente:123', 100)
print(r.get('saldo:cliente:123'))  # Output: 5100
```

### Ejemplo: Lists

```python
# LPUSH agrega al inicio, RPUSH al final
r.rpush('transacciones:123', 'Compra $50', 'Retiro $100', 'Depósito $500')

# LRANGE obtiene un rango (0 a -1 = todos)
ultimas = r.lrange('transacciones:123', 0, -1)
print(ultimas)  # ['Compra $50', 'Retiro $100', 'Depósito $500']
```

### Ejemplo: Hashes

```python
# HSET para campos individuales o múltiples
r.hset('cliente:123', mapping={
    'nombre': 'Juan Pérez',
    'email': 'juan@banco.com',
    'tipo': 'Premium'
})

# HGETALL obtiene todos los campos
cliente = r.hgetall('cliente:123')
print(cliente)  # {'nombre': 'Juan Pérez', 'email': 'juan@banco.com', 'tipo': 'Premium'}
```

---

## 5. Tu Tarea

Ahora es tu turno. Completa las funciones en `src/redis_basics.py`.

### Estructura del Proyecto

```
RD-01-code/
├── src/
│   └── redis_basics.py    # TU CÓDIGO AQUÍ
├── tests/
│   └── test_redis_basics.py
├── .solution/
│   └── redis_basics.py    # Solución (no mirar primero!)
├── requirements.txt
└── validate.sh
```

### Instrucciones

1. Abre `src/redis_basics.py`
2. Completa las funciones marcadas con `# TODO:`
3. Ejecuta los tests: `pytest tests/ -v`
4. Repite hasta que todos los tests pasen

### Funciones a Implementar

```python
# src/redis_basics.py

def store_balance(redis_client, account_id: str, balance: float) -> None:
    """Almacena el saldo de una cuenta.

    Args:
        redis_client: Cliente Redis conectado
        account_id: ID de la cuenta (ej: "ACC-001")
        balance: Saldo a almacenar

    Key format: "balance:{account_id}"
    """
    # TODO: Implementar usando SET

def get_balance(redis_client, account_id: str) -> float:
    """Obtiene el saldo de una cuenta.

    Returns:
        El saldo como float, o 0.0 si no existe
    """
    # TODO: Implementar usando GET

def add_transaction(redis_client, account_id: str, description: str) -> int:
    """Agrega una transacción al historial.

    Key format: "transactions:{account_id}"
    Returns:
        Número total de transacciones después de agregar
    """
    # TODO: Implementar usando RPUSH

def get_recent_transactions(redis_client, account_id: str, count: int = 5) -> list:
    """Obtiene las últimas N transacciones.

    Returns:
        Lista de las últimas N transacciones (más recientes primero)
    """
    # TODO: Implementar usando LRANGE
```

### Ejecutar Tests

```bash
# Todos los tests
pytest tests/ -v

# Solo un test específico
pytest tests/test_redis_basics.py::test_store_balance -v

# Con output detallado
pytest tests/ -v --tb=short
```

### Validacion

```bash
./validate.sh
```

### Necesitas Ayuda?

Consulta los hints en orden progresivo:

1. [Hint 1: Nudge](hints/hint_1_nudge.md) - Pista sutil
2. [Hint 2: Direction](hints/hint_2_direction.md) - Direccion general
3. [Hint 3: Concept](hints/hint_3_concept.md) - Concepto clave
4. [Hint 4: Strategy](hints/hint_4_strategy.md) - Estrategia de solucion
5. [Hint 5: Walkthrough](hints/hint_5_walkthrough.md) - Solucion completa

---

## 6. Verificación de Comprensión

Después de completar el lab, deberías poder responder:

- [ ] ¿Qué comando Redis usas para almacenar un string?
- [ ] ¿Cómo obtienes los últimos 5 elementos de una lista?
- [ ] ¿Por qué INCR es mejor que GET + SET + SET para contadores?
- [ ] ¿Qué pasa si haces GET de una key que no existe?
- [ ] ¿Cuál es la diferencia entre LPUSH y RPUSH?

---

## Criterios de Exito

Tu código debe:

- [ ] Pasar todos los tests (`pytest tests/ -v`)
- [ ] Usar los comandos Redis correctos para cada operación
- [ ] Manejar el caso de keys inexistentes
- [ ] Seguir el formato de key especificado

---

## Comandos Redis de Referencia

```python
# Strings
r.set(key, value)           # Almacenar
r.get(key)                  # Obtener
r.incr(key, amount)         # Incrementar atómico
r.decr(key, amount)         # Decrementar atómico

# Lists
r.rpush(key, *values)       # Agregar al final
r.lpush(key, *values)       # Agregar al inicio
r.lrange(key, start, end)   # Obtener rango (-1 = último)
r.llen(key)                 # Longitud de la lista

# Hashes
r.hset(key, field, value)   # Establecer un campo
r.hset(key, mapping={...})  # Establecer múltiples campos
r.hget(key, field)          # Obtener un campo
r.hgetall(key)              # Obtener todos los campos
```

---

## Limpieza

```bash
# Detener y eliminar contenedor Redis
docker stop redis-lab && docker rm redis-lab
```

---

## Recursos Adicionales

- [redis-py Documentation](https://redis-py.readthedocs.io/)
- [Redis Commands Reference](https://redis.io/commands/)
- [Redis Data Types Tutorial](https://redis.io/docs/data-types/tutorial/)

---

*Lab generado por Knowledge Engine v2 - Enfoque Code*

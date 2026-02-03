# Hint 5: Walkthrough

## Solución Completa

Aquí está la implementación completa de todas las funciones:

```python
def store_balance(redis_client, account_id: str, balance: float) -> None:
    """Almacena el saldo de una cuenta en Redis."""
    key = f"balance:{account_id}"
    redis_client.set(key, balance)


def get_balance(redis_client, account_id: str) -> float:
    """Obtiene el saldo de una cuenta desde Redis."""
    key = f"balance:{account_id}"
    value = redis_client.get(key)
    if value is None:
        return 0.0
    return float(value)


def add_transaction(redis_client, account_id: str, description: str) -> int:
    """Agrega una transacción al historial de una cuenta."""
    key = f"transactions:{account_id}"
    return redis_client.rpush(key, description)


def get_recent_transactions(redis_client, account_id: str, count: int = 5) -> list:
    """Obtiene las últimas N transacciones de una cuenta."""
    key = f"transactions:{account_id}"
    # Get the last 'count' elements
    transactions = redis_client.lrange(key, -count, -1)
    # Reverse to get most recent first
    return list(reversed(transactions))


def store_customer_profile(redis_client, customer_id: str, profile: dict) -> None:
    """Almacena el perfil de un cliente usando un Hash Redis."""
    key = f"customer:{customer_id}"
    redis_client.hset(key, mapping=profile)


def get_customer_profile(redis_client, customer_id: str) -> dict:
    """Obtiene el perfil completo de un cliente."""
    key = f"customer:{customer_id}"
    return redis_client.hgetall(key)
```

### Explicación Detallada

#### Strings (balance)
- `set(key, value)` almacena cualquier tipo serializable
- `get(key)` retorna string o None
- Siempre convertir a float para operaciones numéricas

#### Lists (transactions)
- `rpush(key, value)` agrega al final, retorna nueva longitud
- `lrange(key, start, end)` obtiene rango inclusivo
- Índices negativos cuentan desde el final
- `reversed()` invierte el orden

#### Hashes (customer profile)
- `hset(key, mapping=dict)` almacena todo el diccionario
- `hgetall(key)` retorna diccionario completo
- Perfecto para objetos con múltiples campos

### Ejecución de Tests

```bash
# Instalar dependencias
pip install -r requirements.txt

# Ejecutar tests
pytest tests/ -v

# Ver cobertura
pytest tests/ --cov=src --cov-report=term-missing
```

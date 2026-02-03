"""
RD-01: Introducción a Redis - Funciones Básicas

SOLUTION FILE - Do not look at this until you've tried to solve it yourself!
"""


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

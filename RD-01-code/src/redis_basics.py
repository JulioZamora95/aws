"""
RD-01: Introducción a Redis - Funciones Básicas

Este módulo contiene funciones para interactuar con Redis
usando las estructuras de datos fundamentales.

Tu tarea: Completa las funciones marcadas con TODO.
"""


def store_balance(redis_client, account_id: str, balance: float) -> None:
    """Almacena el saldo de una cuenta en Redis.

    Args:
        redis_client: Cliente Redis conectado
        account_id: ID de la cuenta (ej: "ACC-001")
        balance: Saldo a almacenar

    Key format: "balance:{account_id}"

    Example:
        >>> store_balance(r, "ACC-001", 5000.50)
        # Crea key "balance:ACC-001" con valor "5000.5"
    """
    # TODO: Implementar usando redis_client.set()
    # Hint: Construye la key como f"balance:{account_id}"
    pass


def get_balance(redis_client, account_id: str) -> float:
    """Obtiene el saldo de una cuenta desde Redis.

    Args:
        redis_client: Cliente Redis conectado
        account_id: ID de la cuenta

    Returns:
        El saldo como float, o 0.0 si la cuenta no existe

    Key format: "balance:{account_id}"

    Example:
        >>> get_balance(r, "ACC-001")
        5000.5
        >>> get_balance(r, "NO-EXISTE")
        0.0
    """
    # TODO: Implementar usando redis_client.get()
    # Hint: get() retorna None si la key no existe
    # Hint: El valor retornado es string, conviértelo a float
    pass


def add_transaction(redis_client, account_id: str, description: str) -> int:
    """Agrega una transacción al historial de una cuenta.

    Las transacciones se almacenan en una lista Redis.
    Nuevas transacciones se agregan al FINAL de la lista (RPUSH).

    Args:
        redis_client: Cliente Redis conectado
        account_id: ID de la cuenta
        description: Descripción de la transacción

    Returns:
        Número total de transacciones después de agregar

    Key format: "transactions:{account_id}"

    Example:
        >>> add_transaction(r, "ACC-001", "Depósito $100")
        1
        >>> add_transaction(r, "ACC-001", "Retiro $50")
        2
    """
    # TODO: Implementar usando redis_client.rpush()
    # Hint: rpush() retorna la longitud de la lista después de agregar
    pass


def get_recent_transactions(redis_client, account_id: str, count: int = 5) -> list:
    """Obtiene las últimas N transacciones de una cuenta.

    Retorna las transacciones más recientes primero.

    Args:
        redis_client: Cliente Redis conectado
        account_id: ID de la cuenta
        count: Número de transacciones a obtener (default: 5)

    Returns:
        Lista de las últimas N transacciones (más recientes primero)
        Lista vacía si no hay transacciones

    Key format: "transactions:{account_id}"

    Example:
        >>> # Si hay transacciones: ["T1", "T2", "T3", "T4", "T5"]
        >>> get_recent_transactions(r, "ACC-001", 3)
        ["T5", "T4", "T3"]  # Las 3 más recientes, invertidas
    """
    # TODO: Implementar usando redis_client.lrange()
    # Hint: lrange(key, start, end) obtiene elementos del índice start al end
    # Hint: Índices negativos cuentan desde el final (-1 = último)
    # Hint: Para obtener los últimos N, usa lrange(key, -count, -1)
    # Hint: Invierte la lista para que las más recientes estén primero
    pass


def store_customer_profile(redis_client, customer_id: str, profile: dict) -> None:
    """Almacena el perfil de un cliente usando un Hash Redis.

    Args:
        redis_client: Cliente Redis conectado
        customer_id: ID del cliente
        profile: Diccionario con datos del cliente

    Key format: "customer:{customer_id}"

    Example:
        >>> store_customer_profile(r, "CUST-001", {
        ...     "name": "Juan Pérez",
        ...     "email": "juan@email.com",
        ...     "tier": "Gold"
        ... })
    """
    # TODO: Implementar usando redis_client.hset() con mapping
    # Hint: hset(key, mapping=profile) almacena todos los campos del dict
    pass


def get_customer_profile(redis_client, customer_id: str) -> dict:
    """Obtiene el perfil completo de un cliente.

    Args:
        redis_client: Cliente Redis conectado
        customer_id: ID del cliente

    Returns:
        Diccionario con el perfil del cliente, o {} si no existe

    Key format: "customer:{customer_id}"

    Example:
        >>> get_customer_profile(r, "CUST-001")
        {"name": "Juan Pérez", "email": "juan@email.com", "tier": "Gold"}
    """
    # TODO: Implementar usando redis_client.hgetall()
    # Hint: hgetall() retorna un diccionario vacío si la key no existe
    pass

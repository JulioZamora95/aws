# Hint 4: Strategy

## Estrategia de Solución

### store_balance

```python
def store_balance(redis_client, account_id: str, balance: float) -> None:
    key = f"balance:{account_id}"
    redis_client.set(key, balance)
```

### get_balance

```python
def get_balance(redis_client, account_id: str) -> float:
    key = f"balance:{account_id}"
    value = redis_client.get(key)
    if value is None:
        return 0.0
    return float(value)
```

### add_transaction

```python
def add_transaction(redis_client, account_id: str, description: str) -> int:
    key = f"transactions:{account_id}"
    return redis_client.rpush(key, description)
```

### get_recent_transactions

```python
def get_recent_transactions(redis_client, account_id: str, count: int = 5) -> list:
    key = f"transactions:{account_id}"
    transactions = redis_client.lrange(key, -count, -1)
    return list(reversed(transactions))
```

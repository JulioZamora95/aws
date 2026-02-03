# Hint 2: Direction

## Dirección General

### Para strings (balance):

```python
# Construye la key usando f-string
key = f"balance:{account_id}"

# SET para guardar
redis_client.set(key, value)

# GET para obtener (retorna None si no existe)
value = redis_client.get(key)
```

### Para listas (transactions):

```python
# RPUSH agrega al final, retorna longitud
length = redis_client.rpush(key, item)

# LRANGE obtiene un rango
# (start, end) donde -1 = último elemento
items = redis_client.lrange(key, 0, -1)  # todos
items = redis_client.lrange(key, -5, -1)  # últimos 5
```

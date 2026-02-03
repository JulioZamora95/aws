# Hint 3: Concept

## Conceptos Clave

### Manejo de valores None

Cuando haces `get()` de una key que no existe, Redis retorna `None`:

```python
value = redis_client.get("no-existe")
# value es None

# Debes manejar este caso:
if value is None:
    return 0.0
return float(value)
```

### Índices negativos en LRANGE

Redis usa índices negativos para contar desde el final:
- `-1` = último elemento
- `-2` = penúltimo elemento
- `-5` = quinto desde el final

```python
# Obtener los últimos 5 elementos
redis_client.lrange(key, -5, -1)
```

### Invertir listas

Para mostrar "más recientes primero", invierte la lista:

```python
items = redis_client.lrange(key, -5, -1)
items_reversed = list(reversed(items))
```

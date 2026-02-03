# Hint 3: Concept

## Concepto Clave

### Comando create-cache-cluster

El comando crea un cluster de ElastiCache pero **no espera** a que esté listo.

La creación del cluster toma 5-10 minutos. Durante ese tiempo el estado es "creating".

### Comando wait

AWS CLI tiene comandos `wait` que bloquean hasta que un recurso alcance cierto estado:

```bash
aws elasticache wait cache-cluster-available --cache-cluster-id <id>
```

Este comando:
- Verifica el estado cada 15 segundos
- Termina cuando el estado es "available"
- Timeout después de 40 intentos (~10 minutos)

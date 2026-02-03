# Hint 4: Strategy

## Estrategia de Solución

Tu script debe hacer dos cosas:

### 1. Crear el cluster

```bash
aws elasticache create-cache-cluster \
    --cache-cluster-id ??? \
    --engine ??? \
    --cache-node-type ??? \
    --num-cache-nodes ???
```

Reemplaza `???` con las variables correspondientes (`$CLUSTER_ID`, etc.)

### 2. Esperar disponibilidad

```bash
aws elasticache wait cache-cluster-available \
    --cache-cluster-id ???
```

### Tip de bash

Usa `\` al final de cada línea para dividir comandos largos:

```bash
aws elasticache create-cache-cluster \
    --cache-cluster-id $CLUSTER_ID \
    --engine $ENGINE
```

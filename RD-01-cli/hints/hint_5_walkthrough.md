# Hint 5: Walkthrough

## Solución Completa

Aquí está el script completo que debes escribir en `02_create_cluster.sh`:

```bash
#!/bin/bash
# 02_create_cluster.sh - Create ElastiCache cluster
# RD-01 CLI Lab

set -euo pipefail

echo "=== Creating ElastiCache Cluster ==="

# Variables
CLUSTER_ID="RD-01-cluster"
ENGINE="redis"
NODE_TYPE="cache.t3.micro"
NUM_NODES=1

echo "Configuration:"
echo "  Cluster ID: $CLUSTER_ID"
echo "  Engine: $ENGINE"
echo "  Node Type: $NODE_TYPE"
echo "  Num Nodes: $NUM_NODES"
echo ""

# Create the ElastiCache cluster
echo "Creating cluster..."
aws elasticache create-cache-cluster \
    --cache-cluster-id $CLUSTER_ID \
    --engine $ENGINE \
    --cache-node-type $NODE_TYPE \
    --num-cache-nodes $NUM_NODES

echo ""
echo "Cluster creation initiated."
echo "Waiting for cluster to be available (this may take 5-10 minutes)..."

# Wait for cluster to be available
aws elasticache wait cache-cluster-available \
    --cache-cluster-id $CLUSTER_ID

echo ""
echo "SUCCESS: Cluster $CLUSTER_ID is now available!"
echo "Run 04_verify.sh to see cluster details."
```

### Explicación

1. **Variables**: Definimos las 4 variables requeridas
2. **create-cache-cluster**: Crea el cluster con los parámetros
3. **wait**: Bloquea hasta que el cluster esté disponible
4. **Mensajes**: Informamos al usuario qué está pasando

### Verificación

Después de ejecutar, usa:

```bash
aws elasticache describe-cache-clusters \
    --cache-cluster-id RD-01-cluster \
    --output table
```

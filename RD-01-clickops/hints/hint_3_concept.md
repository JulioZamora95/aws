# Hint 3: Concept

## Concepto Clave

### Cluster Mode Enabled vs Disabled

**Cluster Mode Disabled (CMD)**:
- Un solo shard (partición de datos)
- Máximo 5 réplicas de lectura
- Ideal para cargas de trabajo que caben en un nodo
- Failover automático entre primary y replica

**Cluster Mode Enabled (CME)**:
- Múltiples shards (hasta 500)
- Datos distribuidos por hash slots
- Escala horizontalmente (más datos, más nodos)
- Necesario cuando los datos exceden la memoria de un nodo

### Para este lab introductorio

Usa **Cluster Mode Disabled** - es más simple y suficiente para aprender los conceptos básicos.

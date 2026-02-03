# Hint 4: Strategy

## Estrategia de Solución

Para responder las preguntas de verificación:

### 1. Diferencia Cluster Mode
En el asistente de creación, la primera opción es "Cluster mode". Haz clic en "Info" junto a cada opción para ver la explicación de AWS.

### 2. Tipos de nodo para desarrollo
Busca la sección "Node type" y filtra por familia "t3". El tipo `cache.t3.micro` es elegible para Free Tier y perfecto para desarrollo.

### 3. Multi-AZ
En la sección "Availability", activa "Multi-AZ" y selecciona "Auto-failover". Esto despliega réplicas en zonas de disponibilidad diferentes.

### 4. Por qué Redis es rápido
No está en la consola - es arquitectura interna:
- Single-threaded = sin locks
- Todo en memoria = nanosegundos
- I/O multiplexing = maneja miles de conexiones

### 5. RDB vs AOF
Busca en la sección "Backup":
- **RDB**: Snapshots automáticos (configurable en días de retención)
- **AOF**: No expuesto directamente en consola, se configura via parameter groups

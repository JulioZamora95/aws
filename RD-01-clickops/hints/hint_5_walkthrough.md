# Hint 5: Walkthrough

## Solución Visual Completa

### Respuestas a las Preguntas de Verificación

#### 1. ¿Qué diferencia hay entre "Cluster mode enabled" y "disabled"?

| Aspecto | Disabled | Enabled |
|---------|----------|---------|
| Shards | 1 | 1-500 |
| Max datos | ~200GB | ~100TB+ |
| Réplicas por shard | 0-5 | 0-5 |
| Escalabilidad | Vertical | Horizontal |
| Caso de uso | Apps pequeñas/medianas | Apps de gran escala |

#### 2. ¿Qué tipo de nodo usarías para desarrollo?

**`cache.t3.micro`** - Free Tier eligible
- 2 vCPUs
- 0.5 GB RAM
- Network: Low to Moderate
- Costo: $0 en Free Tier (750 horas/mes)

#### 3. ¿Cómo se configura Multi-AZ?

1. En "Availability", selecciona **Multi-AZ**
2. Activa **Auto-failover**
3. Selecciona al menos **1 replica**
4. AWS desplegará:
   - Primary en AZ-a
   - Replica en AZ-b
   - Failover automático si primary falla

#### 4. ¿Por qué Redis es rápido con un solo hilo?

```
┌─────────────────────────────────────────────────────────┐
│                    REDIS SINGLE-THREADED                │
├─────────────────────────────────────────────────────────┤
│                                                         │
│   Sin locks = Sin overhead de sincronización            │
│   Sin context switching = CPU 100% procesando           │
│   I/O multiplexing = Miles de conexiones en un hilo    │
│   En memoria = Nanosegundos vs Milisegundos (disco)    │
│                                                         │
│   Resultado: 500,000+ operaciones/segundo               │
└─────────────────────────────────────────────────────────┘
```

#### 5. ¿Diferencia entre RDB y AOF?

| Característica | RDB | AOF |
|---------------|-----|-----|
| Qué es | Snapshot binario | Log de operaciones |
| Frecuencia | Periódica (configurable) | Cada operación |
| Tamaño | Compacto | Más grande |
| Recuperación | Rápida | Más lenta |
| Pérdida de datos | Entre snapshots | Mínima (1 segundo) |
| Uso CPU | Fork periódico | Append continuo |

**En producción**: Usa ambos (RDB para backups, AOF para durabilidad).

---

### Ubicación de opciones en la consola

```
ElastiCache Console
│
├── Dashboard
│   └── Overview de todos los clusters
│
├── Redis clusters (← aquí explorar)
│   ├── Lista de clusters
│   └── Create Redis cluster
│       ├── Cluster info
│       │   └── Cluster mode (enabled/disabled)
│       ├── Cluster settings
│       │   ├── Node type (← tipos de nodo)
│       │   └── Number of replicas
│       ├── Connectivity
│       │   └── VPC, Subnets, Security groups
│       ├── Security
│       │   └── Encryption, Auth
│       └── Backup (← RDB config)
│           ├── Enable automatic backups
│           └── Backup retention period
│
└── Memcached clusters
    └── (similar pero sin replicación)
```

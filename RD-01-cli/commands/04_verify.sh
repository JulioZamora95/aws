#!/bin/bash
# 04_verify.sh - Verify cluster status
# RD-01 CLI Lab

set -euo pipefail

echo "=== Verifying ElastiCache Cluster ==="

CLUSTER_ID="RD-01-cluster"

echo "Checking cluster: $CLUSTER_ID"
echo ""

# Get cluster status
STATUS=$(aws elasticache describe-cache-clusters \
    --cache-cluster-id "$CLUSTER_ID" \
    --query 'CacheClusters[0].CacheClusterStatus' \
    --output text 2>/dev/null || echo "NOT_FOUND")

if [ "$STATUS" = "NOT_FOUND" ]; then
    echo "ERROR: Cluster not found"
    exit 1
fi

echo "Cluster Status: $STATUS"

if [ "$STATUS" = "available" ]; then
    echo ""
    echo "=== Cluster Details ==="
    aws elasticache describe-cache-clusters \
        --cache-cluster-id "$CLUSTER_ID" \
        --show-cache-node-info \
        --output table

    echo ""
    echo "SUCCESS: Cluster is available and ready!"
else
    echo ""
    echo "WARNING: Cluster is not yet available (status: $STATUS)"
    echo "Run this script again in a few minutes."
fi

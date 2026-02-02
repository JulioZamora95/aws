#!/bin/bash
# cleanup.sh - Delete all resources created in this lab
# RD-01 CLI Lab

set -euo pipefail

echo "=== Cleanup: Introducción a Redis ==="
echo ""

CLUSTER_ID="RD-01-cluster"

echo "WARNING: This will delete the following resources:"
echo "  - ElastiCache Cluster: $CLUSTER_ID"
echo ""

read -p "Are you sure you want to continue? (y/N) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo "Deleting cluster $CLUSTER_ID..."
aws elasticache delete-cache-cluster \
    --cache-cluster-id "$CLUSTER_ID" \
    2>/dev/null || echo "Cluster not found or already deleted"

echo ""
echo "Waiting for cluster to be deleted..."
aws elasticache wait cache-cluster-deleted \
    --cache-cluster-id "$CLUSTER_ID" \
    2>/dev/null || echo "Done waiting"

echo ""
echo "Cleanup complete!"

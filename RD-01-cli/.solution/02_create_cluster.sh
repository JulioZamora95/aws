#!/bin/bash
# 02_create_cluster.sh - Create ElastiCache cluster
# RD-01 CLI Lab - SOLUTION
#
# This is the complete solution for the student exercise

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

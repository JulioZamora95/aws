#!/bin/bash
# 02_create_cluster.sh - Create ElastiCache cluster
# RD-01 CLI Lab
#
# TODO: Complete this script to create an ElastiCache cluster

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

# TODO: Write the aws elasticache create-cache-cluster command
# Hint: Use the variables defined above
#
# aws elasticache create-cache-cluster \
#     --cache-cluster-id $CLUSTER_ID \
#     --engine $ENGINE \
#     --cache-node-type $NODE_TYPE \
#     --num-cache-nodes $NUM_NODES

echo "TODO: Implement cluster creation command"

# TODO: Wait for cluster to be available
# Hint: aws elasticache wait cache-cluster-available --cache-cluster-id $CLUSTER_ID

echo "TODO: Implement wait for availability"

echo ""
echo "Cluster creation initiated. Run 04_verify.sh to check status."

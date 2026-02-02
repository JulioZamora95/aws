#!/bin/bash
# 01_setup.sh - Initial setup for RD-01 CLI lab
# This script verifies prerequisites and sets up the environment

set -euo pipefail

echo "=== Introducción a Redis - CLI Lab Setup ==="
echo ""

# Check AWS CLI
echo "Checking AWS CLI..."
if ! command -v aws &> /dev/null; then
    echo "ERROR: AWS CLI not found. Please install it first."
    exit 1
fi
aws --version

# Check credentials
echo ""
echo "Checking AWS credentials..."
if ! aws sts get-caller-identity &> /dev/null; then
    echo "ERROR: AWS credentials not configured. Run 'aws configure' first."
    exit 1
fi
aws sts get-caller-identity --output table

# Check jq
echo ""
echo "Checking jq..."
if ! command -v jq &> /dev/null; then
    echo "WARNING: jq not found. Some scripts may not work properly."
else
    jq --version
fi

# Set environment variables
export CLUSTER_ID="RD-01-cluster"
export AWS_REGION="${AWS_REGION:-us-east-1}"

echo ""
echo "=== Environment configured ==="
echo "CLUSTER_ID: $CLUSTER_ID"
echo "AWS_REGION: $AWS_REGION"
echo ""
echo "Setup complete. Proceed to 02_create_cluster.sh"

#!/bin/bash
#===============================================================================
# INSTRUCTOR SETUP: Shared IAM User for Multi-Tenant Labs
#===============================================================================
# PURPOSE:    Create a shared IAM user with permissions boundary for labs
# REQUIRES:   IAM admin permissions
# REGION:     Configurable via LAB_REGION (default: us-east-1)
#
# USAGE:
#   export LAB_REGION="us-east-1"
#   ./setup-shared-user.sh
#
# CREATES:
#   - Permissions Boundary: LabPermissionsBoundary
#   - IAM Policy: LabStudentPolicy
#   - IAM User: lab-students
#   - Access Keys: Saved to credentials-lab-students.txt
#===============================================================================

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
LAB_REGION="${LAB_REGION:-us-east-1}"
IAM_USER_NAME="lab-students"
PERMISSIONS_BOUNDARY_NAME="LabPermissionsBoundary"
IDENTITY_POLICY_NAME="LabStudentPolicy"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CREDENTIALS_FILE="$SCRIPT_DIR/credentials-$IAM_USER_NAME.txt"

echo -e "${BLUE}"
echo "======================================================"
echo "  Instructor Setup: Shared IAM User"
echo "======================================================"
echo -e "${NC}"
echo ""
echo "  Region:     $LAB_REGION"
echo "  IAM User:   $IAM_USER_NAME"
echo ""

#-------------------------------------------------------------------------------
# Pre-flight Checks
#-------------------------------------------------------------------------------
echo -e "${YELLOW}[1/5]${NC} Verificando permisos de administrador IAM..."

if ! aws iam get-user &> /dev/null; then
    echo -e "${RED}ERROR:${NC} No tienes credenciales AWS configuradas"
    exit 1
fi

# Check if we can create IAM resources
if ! aws iam list-policies --max-items 1 &> /dev/null; then
    echo -e "${RED}ERROR:${NC} No tienes permisos de IAM admin"
    exit 1
fi

ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)
echo -e "  ${GREEN}✓${NC} Account ID: $ACCOUNT_ID"
echo -e "  ${GREEN}✓${NC} Permisos IAM verificados"

#-------------------------------------------------------------------------------
# Create Permissions Boundary
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[2/5]${NC} Creando Permissions Boundary..."

# Check if boundary already exists
if aws iam get-policy --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$PERMISSIONS_BOUNDARY_NAME" &> /dev/null; then
    echo -e "  ${YELLOW}!${NC} Permissions Boundary ya existe, actualizando..."
    # Delete existing versions except default
    VERSIONS=$(aws iam list-policy-versions --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$PERMISSIONS_BOUNDARY_NAME" \
        --query 'Versions[?!IsDefaultVersion].VersionId' --output text)
    for v in $VERSIONS; do
        aws iam delete-policy-version --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$PERMISSIONS_BOUNDARY_NAME" --version-id "$v" || true
    done
fi

# Create the permissions boundary policy document
cat > /tmp/permissions-boundary.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "RegionRestriction",
      "Effect": "Deny",
      "Action": "*",
      "Resource": "*",
      "Condition": {
        "StringNotEquals": {
          "aws:RequestedRegion": "$LAB_REGION"
        },
        "Bool": {
          "aws:ViaAWSService": "false"
        }
      }
    },
    {
      "Sid": "DenyIAMModification",
      "Effect": "Deny",
      "Action": [
        "iam:*",
        "organizations:*",
        "account:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "DenyBillingAccess",
      "Effect": "Deny",
      "Action": [
        "aws-portal:*",
        "budgets:*",
        "ce:*",
        "cur:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "DenyDestructiveActions",
      "Effect": "Deny",
      "Action": [
        "elasticache:DeleteReplicationGroup",
        "elasticache:DeleteGlobalReplicationGroup",
        "ec2:DeleteVpc",
        "ec2:DeleteSubnet"
      ],
      "Resource": "*",
      "Condition": {
        "StringNotLike": {
          "aws:ResourceTag/SessionId": "*"
        }
      }
    },
    {
      "Sid": "AllowElastiCache",
      "Effect": "Allow",
      "Action": [
        "elasticache:*"
      ],
      "Resource": "*"
    },
    {
      "Sid": "AllowEC2ForElastiCache",
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeVpcs",
        "ec2:DescribeSubnets",
        "ec2:DescribeSecurityGroups",
        "ec2:DescribeAvailabilityZones",
        "ec2:CreateSecurityGroup",
        "ec2:DeleteSecurityGroup",
        "ec2:AuthorizeSecurityGroupIngress",
        "ec2:AuthorizeSecurityGroupEgress",
        "ec2:RevokeSecurityGroupIngress",
        "ec2:RevokeSecurityGroupEgress",
        "ec2:CreateTags",
        "ec2:DeleteTags"
      ],
      "Resource": "*"
    },
    {
      "Sid": "AllowCloudWatchRead",
      "Effect": "Allow",
      "Action": [
        "cloudwatch:GetMetricData",
        "cloudwatch:GetMetricStatistics",
        "cloudwatch:ListMetrics",
        "cloudwatch:DescribeAlarms",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams",
        "logs:GetLogEvents"
      ],
      "Resource": "*"
    },
    {
      "Sid": "AllowSTSGetCallerIdentity",
      "Effect": "Allow",
      "Action": [
        "sts:GetCallerIdentity"
      ],
      "Resource": "*"
    },
    {
      "Sid": "AllowServiceQuotasRead",
      "Effect": "Allow",
      "Action": [
        "servicequotas:GetServiceQuota",
        "servicequotas:ListServiceQuotas"
      ],
      "Resource": "*"
    }
  ]
}
EOF

# Create or update the policy
if aws iam get-policy --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$PERMISSIONS_BOUNDARY_NAME" &> /dev/null; then
    aws iam create-policy-version \
        --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$PERMISSIONS_BOUNDARY_NAME" \
        --policy-document file:///tmp/permissions-boundary.json \
        --set-as-default > /dev/null
else
    aws iam create-policy \
        --policy-name "$PERMISSIONS_BOUNDARY_NAME" \
        --policy-document file:///tmp/permissions-boundary.json \
        --description "Permissions boundary for lab students - restricts to $LAB_REGION" > /dev/null
fi

echo -e "  ${GREEN}✓${NC} Permissions Boundary: $PERMISSIONS_BOUNDARY_NAME"

#-------------------------------------------------------------------------------
# Create Identity Policy
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[3/5]${NC} Creando Identity Policy..."

cat > /tmp/identity-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ElastiCacheFullAccess",
      "Effect": "Allow",
      "Action": [
        "elasticache:CreateCacheCluster",
        "elasticache:CreateCacheSubnetGroup",
        "elasticache:CreateCacheParameterGroup",
        "elasticache:CreateReplicationGroup",
        "elasticache:DeleteCacheCluster",
        "elasticache:DeleteCacheSubnetGroup",
        "elasticache:DeleteCacheParameterGroup",
        "elasticache:Describe*",
        "elasticache:List*",
        "elasticache:ModifyCacheCluster",
        "elasticache:ModifyCacheSubnetGroup",
        "elasticache:ModifyCacheParameterGroup",
        "elasticache:AddTagsToResource",
        "elasticache:RemoveTagsFromResource"
      ],
      "Resource": "*"
    },
    {
      "Sid": "EC2SecurityGroupManagement",
      "Effect": "Allow",
      "Action": [
        "ec2:CreateSecurityGroup",
        "ec2:DeleteSecurityGroup",
        "ec2:AuthorizeSecurityGroupIngress",
        "ec2:AuthorizeSecurityGroupEgress",
        "ec2:RevokeSecurityGroupIngress",
        "ec2:RevokeSecurityGroupEgress",
        "ec2:DescribeSecurityGroups",
        "ec2:DescribeVpcs",
        "ec2:DescribeSubnets",
        "ec2:DescribeAvailabilityZones",
        "ec2:CreateTags",
        "ec2:DeleteTags"
      ],
      "Resource": "*"
    },
    {
      "Sid": "CloudWatchReadOnly",
      "Effect": "Allow",
      "Action": [
        "cloudwatch:GetMetricData",
        "cloudwatch:GetMetricStatistics",
        "cloudwatch:ListMetrics",
        "cloudwatch:DescribeAlarms"
      ],
      "Resource": "*"
    },
    {
      "Sid": "STSIdentity",
      "Effect": "Allow",
      "Action": [
        "sts:GetCallerIdentity"
      ],
      "Resource": "*"
    }
  ]
}
EOF

# Create or update the policy
if aws iam get-policy --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$IDENTITY_POLICY_NAME" &> /dev/null; then
    VERSIONS=$(aws iam list-policy-versions --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$IDENTITY_POLICY_NAME" \
        --query 'Versions[?!IsDefaultVersion].VersionId' --output text)
    for v in $VERSIONS; do
        aws iam delete-policy-version --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$IDENTITY_POLICY_NAME" --version-id "$v" || true
    done
    aws iam create-policy-version \
        --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$IDENTITY_POLICY_NAME" \
        --policy-document file:///tmp/identity-policy.json \
        --set-as-default > /dev/null
else
    aws iam create-policy \
        --policy-name "$IDENTITY_POLICY_NAME" \
        --policy-document file:///tmp/identity-policy.json \
        --description "Identity policy for lab students" > /dev/null
fi

echo -e "  ${GREEN}✓${NC} Identity Policy: $IDENTITY_POLICY_NAME"

#-------------------------------------------------------------------------------
# Create IAM User
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[4/5]${NC} Creando IAM User..."

# Check if user exists
if aws iam get-user --user-name "$IAM_USER_NAME" &> /dev/null; then
    echo -e "  ${YELLOW}!${NC} Usuario ya existe, actualizando..."
else
    aws iam create-user --user-name "$IAM_USER_NAME" > /dev/null
    echo -e "  ${GREEN}✓${NC} Usuario creado: $IAM_USER_NAME"
fi

# Attach permissions boundary
aws iam put-user-permissions-boundary \
    --user-name "$IAM_USER_NAME" \
    --permissions-boundary "arn:aws:iam::$ACCOUNT_ID:policy/$PERMISSIONS_BOUNDARY_NAME"

# Attach identity policy
aws iam attach-user-policy \
    --user-name "$IAM_USER_NAME" \
    --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$IDENTITY_POLICY_NAME"

echo -e "  ${GREEN}✓${NC} Políticas attached"

#-------------------------------------------------------------------------------
# Create Access Keys
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[5/5]${NC} Generando Access Keys..."

# Delete existing keys (max 2 per user)
EXISTING_KEYS=$(aws iam list-access-keys --user-name "$IAM_USER_NAME" --query 'AccessKeyMetadata[*].AccessKeyId' --output text)
for key in $EXISTING_KEYS; do
    aws iam delete-access-key --user-name "$IAM_USER_NAME" --access-key-id "$key" || true
done

# Create new access key
KEY_OUTPUT=$(aws iam create-access-key --user-name "$IAM_USER_NAME" --output json)
ACCESS_KEY_ID=$(echo "$KEY_OUTPUT" | jq -r '.AccessKey.AccessKeyId')
SECRET_ACCESS_KEY=$(echo "$KEY_OUTPUT" | jq -r '.AccessKey.SecretAccessKey')

# Save to file
cat > "$CREDENTIALS_FILE" << EOF
#===============================================================================
# AWS Credentials for Lab Students
#===============================================================================
# Generated: $(date -u +"%Y-%m-%dT%H:%M:%SZ")
# Region: $LAB_REGION
# Account: $ACCOUNT_ID
#
# SECURITY NOTICE:
# - These credentials are for lab use ONLY
# - Region is restricted to: $LAB_REGION
# - Only ElastiCache and related services are permitted
# - Delete these credentials after the bootcamp ends
#===============================================================================

export AWS_ACCESS_KEY_ID="$ACCESS_KEY_ID"
export AWS_SECRET_ACCESS_KEY="$SECRET_ACCESS_KEY"
export AWS_DEFAULT_REGION="$LAB_REGION"

# For students to copy/paste:
# AWS_ACCESS_KEY_ID=$ACCESS_KEY_ID
# AWS_SECRET_ACCESS_KEY=$SECRET_ACCESS_KEY
# AWS_DEFAULT_REGION=$LAB_REGION
EOF

chmod 600 "$CREDENTIALS_FILE"

echo -e "  ${GREEN}✓${NC} Access Keys generadas"
echo -e "  ${GREEN}✓${NC} Guardadas en: $CREDENTIALS_FILE"

#-------------------------------------------------------------------------------
# Summary
#-------------------------------------------------------------------------------
echo ""
echo -e "${GREEN}======================================================"
echo "  Setup Completado"
echo "======================================================${NC}"
echo ""
echo "  Recursos Creados:"
echo "  ─────────────────"
echo "  • Permissions Boundary: $PERMISSIONS_BOUNDARY_NAME"
echo "  • Identity Policy:      $IDENTITY_POLICY_NAME"
echo "  • IAM User:             $IAM_USER_NAME"
echo "  • Credentials File:     $CREDENTIALS_FILE"
echo ""
echo "  Restricciones Aplicadas:"
echo "  ────────────────────────"
echo "  • Región:      Solo $LAB_REGION"
echo "  • Servicios:   ElastiCache, EC2 (SG), CloudWatch (read)"
echo "  • Denegados:   IAM, Billing, Organizations, VPC/Subnet delete"
echo ""
echo -e "  ${YELLOW}Próximos Pasos:${NC}"
echo "  ───────────────"
echo "  1. Distribuye las credenciales a los estudiantes"
echo "  2. Asigna Session IDs únicos (ej: student01, student02)"
echo "  3. Los estudiantes ejecutarán: ./scripts/multi-tenant-bootstrap.sh"
echo ""
echo -e "  ${RED}IMPORTANTE:${NC}"
echo "  • Elimina las credenciales después del bootcamp"
echo "  • Monitorea el uso con CloudWatch"
echo ""
echo "======================================================"

# Cleanup temp files
rm -f /tmp/permissions-boundary.json /tmp/identity-policy.json

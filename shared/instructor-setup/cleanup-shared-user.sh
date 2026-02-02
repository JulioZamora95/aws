#!/bin/bash
#===============================================================================
# INSTRUCTOR CLEANUP: Remove Shared IAM User and Resources
#===============================================================================
# PURPOSE:    Clean up all resources created by setup-shared-user.sh
# REQUIRES:   IAM admin permissions
#
# USAGE:
#   ./cleanup-shared-user.sh
#===============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

IAM_USER_NAME="lab-students"
PERMISSIONS_BOUNDARY_NAME="LabPermissionsBoundary"
IDENTITY_POLICY_NAME="LabStudentPolicy"

echo -e "${BLUE}"
echo "======================================================"
echo "  Instructor Cleanup: Remove Shared IAM User"
echo "======================================================"
echo -e "${NC}"
echo ""

ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)

echo -e "${YELLOW}⚠️  ADVERTENCIA${NC}"
echo ""
echo "  Esto eliminará:"
echo "  • IAM User: $IAM_USER_NAME"
echo "  • Policy: $PERMISSIONS_BOUNDARY_NAME"
echo "  • Policy: $IDENTITY_POLICY_NAME"
echo ""
read -p "  ¿Continuar? (y/N): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "  Cancelado."
    exit 0
fi

echo ""

#-------------------------------------------------------------------------------
# Delete Access Keys
#-------------------------------------------------------------------------------
echo -e "${YELLOW}[1/4]${NC} Eliminando Access Keys..."
if aws iam get-user --user-name "$IAM_USER_NAME" &> /dev/null; then
    KEYS=$(aws iam list-access-keys --user-name "$IAM_USER_NAME" --query 'AccessKeyMetadata[*].AccessKeyId' --output text)
    for key in $KEYS; do
        aws iam delete-access-key --user-name "$IAM_USER_NAME" --access-key-id "$key" && echo -e "  ${GREEN}✓${NC} Key deleted: $key"
    done
else
    echo -e "  ${YELLOW}!${NC} Usuario no existe"
fi

#-------------------------------------------------------------------------------
# Detach Policies from User
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[2/4]${NC} Desvinculando políticas..."
if aws iam get-user --user-name "$IAM_USER_NAME" &> /dev/null; then
    # Remove permissions boundary
    aws iam delete-user-permissions-boundary --user-name "$IAM_USER_NAME" 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} Permissions boundary removed" || true

    # Detach managed policies
    ATTACHED=$(aws iam list-attached-user-policies --user-name "$IAM_USER_NAME" --query 'AttachedPolicies[*].PolicyArn' --output text)
    for policy in $ATTACHED; do
        aws iam detach-user-policy --user-name "$IAM_USER_NAME" --policy-arn "$policy" && \
            echo -e "  ${GREEN}✓${NC} Policy detached: $(basename $policy)"
    done
fi

#-------------------------------------------------------------------------------
# Delete IAM User
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[3/4]${NC} Eliminando IAM User..."
if aws iam get-user --user-name "$IAM_USER_NAME" &> /dev/null; then
    aws iam delete-user --user-name "$IAM_USER_NAME"
    echo -e "  ${GREEN}✓${NC} User deleted: $IAM_USER_NAME"
else
    echo -e "  ${YELLOW}!${NC} Usuario no existe"
fi

#-------------------------------------------------------------------------------
# Delete Policies
#-------------------------------------------------------------------------------
echo ""
echo -e "${YELLOW}[4/4]${NC} Eliminando políticas..."

for POLICY_NAME in "$PERMISSIONS_BOUNDARY_NAME" "$IDENTITY_POLICY_NAME"; do
    POLICY_ARN="arn:aws:iam::$ACCOUNT_ID:policy/$POLICY_NAME"
    if aws iam get-policy --policy-arn "$POLICY_ARN" &> /dev/null; then
        # Delete non-default versions first
        VERSIONS=$(aws iam list-policy-versions --policy-arn "$POLICY_ARN" \
            --query 'Versions[?!IsDefaultVersion].VersionId' --output text)
        for v in $VERSIONS; do
            aws iam delete-policy-version --policy-arn "$POLICY_ARN" --version-id "$v"
        done
        # Delete the policy
        aws iam delete-policy --policy-arn "$POLICY_ARN"
        echo -e "  ${GREEN}✓${NC} Policy deleted: $POLICY_NAME"
    else
        echo -e "  ${YELLOW}!${NC} Policy no existe: $POLICY_NAME"
    fi
done

#-------------------------------------------------------------------------------
# Summary
#-------------------------------------------------------------------------------
echo ""
echo -e "${GREEN}======================================================"
echo "  Cleanup Completado"
echo "======================================================${NC}"
echo ""
echo "  Todos los recursos del lab han sido eliminados."
echo ""
echo -e "  ${YELLOW}Nota:${NC} Los recursos de ElastiCache creados por estudiantes"
echo "  deben limpiarse por separado si aún existen."
echo ""

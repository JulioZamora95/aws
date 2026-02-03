#!/bin/bash
# Lab Validation Script for Introducción a Redis (CLI)
# Module ID: RD-01
# Diataxis Type: explanation
# Difficulty: beginner
# Approach: CLI

set -e

echo "======================================"
echo "Lab Validation: RD-01 (CLI)"
echo "======================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

PASSED=0
FAILED=0
WARNINGS=0

# Helper functions
pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED++))
}

fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAILED++))
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    ((WARNINGS++))
}

# ============================================
# 1. Structure Validation
# ============================================
echo "1. Checking lab structure..."

if [ -d "commands" ]; then
    pass "commands/ directory exists"
else
    fail "commands/ directory not found"
fi

if [ -f "README.md" ]; then
    pass "README.md exists"
else
    fail "README.md not found"
fi

if [ -d "hints" ]; then
    pass "hints/ directory exists"
else
    warn "hints/ directory not found"
fi

echo ""

# ============================================
# 2. Script Validation
# ============================================
echo "2. Checking CLI scripts..."

SCRIPT_COUNT=$(find commands -name "*.sh" 2>/dev/null | wc -l)
if [ "$SCRIPT_COUNT" -gt 0 ]; then
    pass "Found $SCRIPT_COUNT CLI script(s)"
else
    fail "No CLI scripts found in commands/"
fi

# Check for syntax errors in scripts
SYNTAX_ERRORS=0
for script in commands/*.sh; do
    if [ -f "$script" ]; then
        if ! bash -n "$script" 2>/dev/null; then
            warn "Syntax error in: $script"
            ((SYNTAX_ERRORS++))
        fi
    fi
done

if [ "$SYNTAX_ERRORS" -eq 0 ]; then
    pass "All scripts have valid syntax"
fi

# Check scripts are executable
NON_EXECUTABLE=0
for script in commands/*.sh; do
    if [ -f "$script" ] && [ ! -x "$script" ]; then
        warn "Script not executable: $script"
        ((NON_EXECUTABLE++))
    fi
done

if [ "$NON_EXECUTABLE" -eq 0 ]; then
    pass "All scripts are executable"
fi

echo ""

# ============================================
# 3. AWS Resource Validation
# ============================================
echo "3. Checking AWS resources..."

CLUSTER_ID="RD-01-cluster"

if command -v aws &> /dev/null; then
    # Check AWS CLI configuration
    if aws sts get-caller-identity &> /dev/null; then
        pass "AWS credentials configured"
    else
        fail "AWS credentials not configured"
    fi

    # Check if cluster exists
    CLUSTER_STATUS=$(aws elasticache describe-cache-clusters \
        --cache-cluster-id "$CLUSTER_ID" \
        --query 'CacheClusters[0].CacheClusterStatus' \
        --output text 2>/dev/null || echo "NOT_FOUND")

    if [ "$CLUSTER_STATUS" = "available" ]; then
        pass "ElastiCache cluster '$CLUSTER_ID' is available"
    elif [ "$CLUSTER_STATUS" = "NOT_FOUND" ]; then
        warn "ElastiCache cluster '$CLUSTER_ID' not found (may not have been created yet)"
    else
        warn "ElastiCache cluster status: $CLUSTER_STATUS"
    fi
else
    fail "AWS CLI not available"
fi

echo ""

# ============================================
# 4. TODO Completion Check
# ============================================
echo "4. Checking TODO completion..."

TODO_COUNT=$(grep -r "# TODO:" commands/*.sh 2>/dev/null | wc -l || echo "0")
if [ "$TODO_COUNT" -gt 0 ]; then
    warn "Found $TODO_COUNT TODO item(s) still to complete"
else
    pass "All TODO items completed"
fi

echo ""

# ============================================
# Summary
# ============================================
echo "======================================"
echo "Validation Summary"
echo "======================================"
echo -e "Passed:   ${GREEN}$PASSED${NC}"
echo -e "Failed:   ${RED}$FAILED${NC}"
echo -e "Warnings: ${YELLOW}$WARNINGS${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}Lab validation PASSED!${NC}"
    exit 0
else
    echo -e "${RED}Lab validation FAILED.${NC}"
    echo "Please fix the issues above and run again."
    exit 1
fi

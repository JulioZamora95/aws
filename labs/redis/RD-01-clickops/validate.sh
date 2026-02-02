#!/bin/bash
# Lab Validation Script for Introducción a Redis (ClickOps)
# Module ID: RD-01
# Diataxis Type: explanation
# Difficulty: beginner
# Approach: ClickOps

set -e

echo "======================================"
echo "Lab Validation: RD-01 (ClickOps)"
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

if [ -d "screenshots" ]; then
    pass "screenshots/ directory exists"
else
    fail "screenshots/ directory not found"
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
# 2. Screenshot Validation
# ============================================
echo "2. Checking screenshots..."

SCREENSHOT_COUNT=$(find screenshots -name "*.png" -o -name "*.jpg" 2>/dev/null | wc -l)
if [ "$SCREENSHOT_COUNT" -gt 0 ]; then
    pass "Found $SCREENSHOT_COUNT screenshot(s)"
else
    warn "No screenshots found in screenshots/"
fi

# Check for key screenshots referenced in README
if [ -f "README.md" ]; then
    MISSING_SCREENSHOTS=0
    for img in $(grep -oE 'screenshots/[a-zA-Z0-9_]+\.(png|jpg)' README.md 2>/dev/null || true); do
        if [ ! -f "$img" ]; then
            warn "Missing screenshot: $img"
            ((MISSING_SCREENSHOTS++))
        fi
    done
    if [ "$MISSING_SCREENSHOTS" -eq 0 ]; then
        pass "All referenced screenshots exist"
    fi
fi

echo ""

# ============================================
# 3. AWS Resource Validation
# ============================================
echo "3. Checking AWS resources..."

CLUSTER_ID="RD-01-cluster"

if command -v aws &> /dev/null; then
    # Check if cluster exists
    CLUSTER_STATUS=$(aws elasticache describe-cache-clusters \
        --cache-cluster-id "$CLUSTER_ID" \
        --query 'CacheClusters[0].CacheClusterStatus' \
        --output text 2>/dev/null || echo "NOT_FOUND")

    if [ "$CLUSTER_STATUS" = "available" ]; then
        pass "ElastiCache cluster '$CLUSTER_ID' is available"
    elif [ "$CLUSTER_STATUS" = "NOT_FOUND" ]; then
        warn "ElastiCache cluster '$CLUSTER_ID' not found"
    else
        warn "ElastiCache cluster status: $CLUSTER_STATUS"
    fi
else
    warn "AWS CLI not available, skipping resource check"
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

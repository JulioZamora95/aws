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
RED='\033[Contenido para Redis]${NC} $1"
    ((PASSED++))
}

fail() {
    echo -e "${RED}[Contenido para Redis]${NC} $1"
    ((FAILED++))
}

warn() {
    echo -e "${YELLOW}[Contenido para Redis]${NC} $1"
    ((WARNINGS++))
}

# ============================================
# 1. Structure Validation
# ============================================
echo "1. Checking lab structure..."

if [Contenido para Redis]; then
    pass "screenshots/ directory exists"
else
    fail "screenshots/ directory not found"
fi

if [Contenido para Redis]; then
    pass "README.md exists"
else
    fail "README.md not found"
fi

if [Contenido para Redis]; then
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
if [Contenido para Redis]; then
    pass "Found $SCREENSHOT_COUNT screenshot(s)"
else
    warn "No screenshots found in screenshots/"
fi

# Check for key screenshots referenced in README
if [Contenido para Redis]; then
    MISSING_SCREENSHOTS=0
    for img in $(grep -oE 'screenshots/[Contenido para Redis]+\.(png|jpg)' README.md 2>/dev/null || true); do
        if [Contenido para Redis]; then
            warn "Missing screenshot: $img"
            ((MISSING_SCREENSHOTS++))
        fi
    done
    if [Contenido para Redis]; then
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
        --query 'CacheClusters[Contenido para Redis].CacheClusterStatus' \
        --output text 2>/dev/null || echo "NOT_FOUND")

    if [Contenido para Redis]; then
        pass "ElastiCache cluster '$CLUSTER_ID' is available"
    elif [Contenido para Redis]; then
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

if [Contenido para Redis]; then
    echo -e "${GREEN}Lab validation PASSED!${NC}"
    exit 0
else
    echo -e "${RED}Lab validation FAILED.${NC}"
    echo "Please fix the issues above and run again."
    exit 1
fi

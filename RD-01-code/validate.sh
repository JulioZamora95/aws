#!/bin/bash
# validate.sh - Validate RD-01 Code Lab
# Run all tests and report results

set -e

echo "=== RD-01 Introducción a Redis - Code Lab Validation ==="
echo ""

# Check Python
echo "Checking Python..."
python3 --version || { echo "ERROR: Python 3 required"; exit 1; }

# Check dependencies
echo ""
echo "Checking dependencies..."
pip3 install -q -r requirements.txt

# Run tests
echo ""
echo "Running tests..."
echo "----------------------------------------"

if pytest tests/ -v --tb=short; then
    echo ""
    echo "========================================"
    echo "✅ ALL TESTS PASSED!"
    echo "========================================"
    echo ""
    echo "Congratulations! You've completed RD-01 Code Lab."
    exit 0
else
    echo ""
    echo "========================================"
    echo "❌ SOME TESTS FAILED"
    echo "========================================"
    echo ""
    echo "Review the test output above and fix your implementation."
    echo "Hints are available in the hints/ directory."
    exit 1
fi

#!/usr/bin/env bash
# ArcKit Core Lab Smoke Test
# Validates that the lab environment is correctly set up and functional.
# Runs without Docker for ArcKit Core.

set -euo pipefail

REPO_ROOT="${1:-.}"
cd "$REPO_ROOT"

echo "=== ArcKit Core Lab Smoke Test ==="
echo "Repository: $REPO_ROOT"
echo ""

# Test 1: Generator runs and produces output
echo "Test 1: Data generator"
if python3 -m generator --seed 42 --mode batch --count 10 --output-dir /tmp/smoke-test 2>/dev/null; then
    if [[ -f /tmp/smoke-test/determinations.parquet ]]; then
        COUNT=$(python3 -c "import pandas as pd; print(len(pd.read_parquet('/tmp/smoke-test/determinations.parquet')))")
        echo "  ✓ Generator produced $COUNT records"
    else
        echo "  ✗ Generator output file not found"
        exit 1
    fi
else
    echo "  ✗ Generator failed"
    exit 1
fi

# Test 2: Generator eval mode
echo "Test 2: Evaluation set generator"
if python3 -m generator --seed 42 --mode eval --count 100 --output-dir /tmp/smoke-test 2>/dev/null; then
    if [[ -f /tmp/smoke-test/eval-set.parquet && -f /tmp/smoke-test/eval-ground-truth.parquet ]]; then
        echo "  ✓ Eval set and ground truth generated"
    else
        echo "  ✗ Eval output files not found"
        exit 1
    fi
else
    echo "  ✗ Eval generator failed"
    exit 1
fi

# Test 3: Python dependencies
echo "Test 3: Python dependencies"
if python3 -c "import click, yaml, jinja2, faker, pandas, pyarrow, pytest, rich, tqdm" 2>/dev/null; then
    echo "  ✓ All dependencies importable"
else
    echo "  ✗ Missing dependencies"
    exit 1
fi

# Test 4: Project structure
echo "Test 4: Project structure"
REQUIRED_DIRS=("generator" "src" "tests" "scripts")
for dir in "${REQUIRED_DIRS[@]}"; do
    if [[ -d "$dir" ]]; then
        echo "  ✓ $dir/ exists"
    else
        echo "  ✗ $dir/ missing"
        exit 1
    fi
done

REQUIRED_FILES=("README.md" "Makefile" "requirements.txt" "docker-compose.yml" "smoke-checks.txt")
for file in "${REQUIRED_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        echo "  ✓ $file exists"
    else
        echo "  ✗ $file missing"
        exit 1
    fi
done

# Test 5: Make targets list
echo "Test 5: Make targets"
if make help >/dev/null 2>&1; then
    echo "  ✓ Makefile loads correctly"
else
    echo "  ✗ Makefile has errors"
    exit 1
fi

# Test 6: Traceability command (dry run - just checks command exists)
echo "Test 6: Traceability command availability"
if command -v claude >/dev/null 2>&1 || command -v codex >/dev/null 2>&1 || command -v gemini >/dev/null 2>&1; then
    echo "  ✓ AI assistant CLI available"
else
    echo "  ⚠ No AI assistant CLI found (expected in CI)"
fi

# Test 7: Grader validation (check validate target exists)
echo "Test 7: Grader validation target"
if grep -q "validate:" Makefile; then
    echo "  ✓ Validate target exists in Makefile"
else
    echo "  ✗ Validate target missing"
    exit 1
fi

# Cleanup
rm -rf /tmp/smoke-test

echo ""
echo "=== All smoke tests passed ==="
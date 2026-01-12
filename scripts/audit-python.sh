#!/bin/bash
# Python Dependency Audit Script

set -e

echo "========================================"
echo "Python Dependency Audit"
echo "========================================"
echo ""

# Check if requirements.txt or pyproject.toml exists
if [ ! -f "requirements.txt" ] && [ ! -f "pyproject.toml" ] && [ ! -f "setup.py" ]; then
    echo "❌ No Python dependency file found (requirements.txt, pyproject.toml, setup.py)"
    exit 1
fi

echo "📅 Audit Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Check Python version
echo "🐍 Python version: $(python3 --version)"
echo ""

# Security Audit
echo "🔒 Running security audit..."
echo "----------------------------------------"
if command -v pip-audit &> /dev/null; then
    if pip-audit --format=json > pip-audit.json 2>&1; then
        echo "✅ No vulnerabilities found"
    else
        echo "⚠️  Vulnerabilities found. Check pip-audit.json for details"
        echo "   Run 'pip-audit' for readable output"
    fi
else
    echo "⚠️  pip-audit not installed. Run: pip install pip-audit"

    if command -v safety &> /dev/null; then
        echo "   Using safety as alternative..."
        safety check --json > safety-report.json 2>&1 || echo "⚠️  Vulnerabilities found"
    else
        echo "⚠️  safety not installed either. Run: pip install safety"
    fi
fi
echo ""

# Outdated Packages
echo "📊 Checking for outdated packages..."
echo "----------------------------------------"
pip list --outdated || echo "✅ All packages are up to date"
echo ""

# Dependency Tree
echo "🌳 Dependency tree..."
echo "----------------------------------------"
if command -v pipdeptree &> /dev/null; then
    pipdeptree --warn silence > pipdeptree-report.txt 2>&1
    echo "✅ Dependency tree generated: pipdeptree-report.txt"
    echo ""
    echo "Top-level dependencies:"
    pipdeptree --warn silence | grep -E '^[a-zA-Z]' | head -20
else
    echo "⚠️  pipdeptree not installed. Run: pip install pipdeptree"
fi
echo ""

# Package Size Analysis
echo "📦 Analyzing package sizes..."
echo "----------------------------------------"
if [ -d "venv" ] || [ -d ".venv" ]; then
    SITE_PACKAGES=$(python3 -c "import site; print(site.getsitepackages()[0])" 2>/dev/null || echo "")
    if [ -n "$SITE_PACKAGES" ] && [ -d "$SITE_PACKAGES" ]; then
        echo "Total site-packages size:"
        du -sh "$SITE_PACKAGES"
        echo ""
        echo "Top 10 largest packages:"
        du -sh "$SITE_PACKAGES"/* 2>/dev/null | sort -hr | head -10
    fi
else
    echo "⚠️  Virtual environment not found"
fi
echo ""

# Dependency Count
echo "📈 Dependency statistics..."
echo "----------------------------------------"
if [ -f "requirements.txt" ]; then
    DEPS=$(grep -v '^#' requirements.txt | grep -v '^$' | wc -l)
    echo "Dependencies in requirements.txt: $DEPS"
fi

INSTALLED=$(pip list --format=freeze | wc -l)
echo "Total installed packages: $INSTALLED"
echo ""

# License Check
echo "⚖️  License compliance check..."
echo "----------------------------------------"
if command -v pip-licenses &> /dev/null; then
    pip-licenses --format=markdown --output-file=licenses.md
    echo "✅ License report generated: licenses.md"
    echo ""
    pip-licenses --summary
else
    echo "⚠️  pip-licenses not installed. Run: pip install pip-licenses"
fi
echo ""

# Check for requirements.txt issues
echo "🔍 Checking requirements.txt best practices..."
echo "----------------------------------------"
if [ -f "requirements.txt" ]; then
    UNPINNED=$(grep -v '^#' requirements.txt | grep -v '==' | grep -v '^$' | wc -l)
    if [ $UNPINNED -gt 0 ]; then
        echo "⚠️  $UNPINNED unpinned dependencies found (missing exact versions)"
        echo "   Consider using: pip freeze > requirements.txt"
    else
        echo "✅ All dependencies are pinned"
    fi
else
    echo "⚠️  No requirements.txt found"
fi
echo ""

echo "========================================"
echo "Audit Complete!"
echo "========================================"
echo ""
echo "📄 Reports generated:"
[ -f "pip-audit.json" ] && echo "   - pip-audit.json"
[ -f "safety-report.json" ] && echo "   - safety-report.json"
[ -f "pipdeptree-report.txt" ] && echo "   - pipdeptree-report.txt"
[ -f "licenses.md" ] && echo "   - licenses.md"
echo ""
echo "💡 Next steps:"
echo "   1. Review vulnerabilities: pip-audit"
echo "   2. Update packages: pip install --upgrade <package>"
echo "   3. Consider using poetry or pipenv for better dependency management"
echo "   4. Use pip-review for interactive updates: pip install pip-review && pip-review --interactive"

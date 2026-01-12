#!/bin/bash
# NPM Dependency Audit Script

set -e

echo "========================================"
echo "NPM Dependency Audit"
echo "========================================"
echo ""

# Check if package.json exists
if [ ! -f "package.json" ]; then
    echo "❌ No package.json found in current directory"
    exit 1
fi

echo "📦 Project: $(node -p "require('./package.json').name")"
echo "📅 Audit Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Security Audit
echo "🔒 Running security audit..."
echo "----------------------------------------"
if npm audit --json > npm-audit.json 2>&1; then
    echo "✅ No vulnerabilities found"
else
    CRITICAL=$(cat npm-audit.json | grep -o '"critical":[0-9]*' | cut -d: -f2 || echo 0)
    HIGH=$(cat npm-audit.json | grep -o '"high":[0-9]*' | cut -d: -f2 || echo 0)
    MODERATE=$(cat npm-audit.json | grep -o '"moderate":[0-9]*' | cut -d: -f2 || echo 0)
    LOW=$(cat npm-audit.json | grep -o '"low":[0-9]*' | cut -d: -f2 || echo 0)

    echo "⚠️  Vulnerabilities found:"
    echo "   Critical: $CRITICAL"
    echo "   High: $HIGH"
    echo "   Moderate: $MODERATE"
    echo "   Low: $LOW"
    echo ""
    echo "   Run 'npm audit' for details"
fi
echo ""

# Outdated Packages
echo "📊 Checking for outdated packages..."
echo "----------------------------------------"
npm outdated || echo "✅ All packages are up to date"
echo ""

# Unused Dependencies
echo "🔍 Checking for unused dependencies..."
echo "----------------------------------------"
if command -v depcheck &> /dev/null; then
    depcheck --json > depcheck-report.json 2>&1
    UNUSED=$(cat depcheck-report.json | grep -o '"dependencies":\[.*\]' | grep -o '\[.*\]' || echo "[]")
    if [ "$UNUSED" = "[]" ]; then
        echo "✅ No unused dependencies found"
    else
        echo "⚠️  Unused dependencies found:"
        cat depcheck-report.json | grep -A 100 '"dependencies"'
    fi
else
    echo "⚠️  depcheck not installed. Run: npm install -g depcheck"
fi
echo ""

# Package Size Analysis
echo "📦 Analyzing package sizes..."
echo "----------------------------------------"
if [ -d "node_modules" ]; then
    echo "Total node_modules size:"
    du -sh node_modules
    echo ""
    echo "Top 10 largest packages:"
    du -sh node_modules/* 2>/dev/null | sort -hr | head -10
else
    echo "⚠️  node_modules not found. Run: npm install"
fi
echo ""

# Dependency Count
echo "📈 Dependency statistics..."
echo "----------------------------------------"
DEPS=$(cat package.json | grep -A 1000 '"dependencies"' | grep -c '":' || echo 0)
DEV_DEPS=$(cat package.json | grep -A 1000 '"devDependencies"' | grep -c '":' || echo 0)
echo "Direct dependencies: $DEPS"
echo "Dev dependencies: $DEV_DEPS"

if [ -d "node_modules" ]; then
    TOTAL=$(find node_modules -maxdepth 1 -type d | wc -l)
    echo "Total installed packages: $TOTAL"
fi
echo ""

# License Check
echo "⚖️  License compliance check..."
echo "----------------------------------------"
if command -v license-checker &> /dev/null; then
    license-checker --summary
else
    echo "⚠️  license-checker not installed. Run: npm install -g license-checker"
fi
echo ""

echo "========================================"
echo "Audit Complete!"
echo "========================================"
echo ""
echo "📄 Reports generated:"
echo "   - npm-audit.json"
if command -v depcheck &> /dev/null; then
    echo "   - depcheck-report.json"
fi
echo ""
echo "💡 Next steps:"
echo "   1. Review vulnerabilities: npm audit"
echo "   2. Fix auto-fixable issues: npm audit fix"
echo "   3. Update packages: npx npm-check-updates -i"
echo "   4. Remove unused dependencies manually"

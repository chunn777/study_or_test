#!/bin/bash
# Rust Cargo Dependency Audit Script

set -e

echo "========================================"
echo "Cargo Dependency Audit"
echo "========================================"
echo ""

# Check if Cargo.toml exists
if [ ! -f "Cargo.toml" ]; then
    echo "❌ No Cargo.toml found in current directory"
    exit 1
fi

echo "📦 Project: $(grep '^name' Cargo.toml | head -1 | cut -d'=' -f2 | tr -d ' "')"
echo "📅 Audit Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo "🦀 Rust version: $(rustc --version)"
echo ""

# Security Audit
echo "🔒 Running security audit..."
echo "----------------------------------------"
if command -v cargo-audit &> /dev/null; then
    if cargo audit --json > cargo-audit.json 2>&1; then
        echo "✅ No vulnerabilities found"
    else
        echo "⚠️  Vulnerabilities found!"
        cargo audit
    fi
else
    echo "⚠️  cargo-audit not installed. Run: cargo install cargo-audit"
fi
echo ""

# Outdated Dependencies
echo "📊 Checking for outdated dependencies..."
echo "----------------------------------------"
if command -v cargo-outdated &> /dev/null; then
    cargo outdated || echo "✅ All dependencies are up to date"
else
    echo "⚠️  cargo-outdated not installed. Run: cargo install cargo-outdated"
fi
echo ""

# Unused Dependencies
echo "🔍 Checking for unused dependencies..."
echo "----------------------------------------"
if command -v cargo-udeps &> /dev/null; then
    echo "Running cargo-udeps (requires nightly)..."
    if cargo +nightly udeps 2>&1 | tee cargo-udeps.txt; then
        echo "✅ No unused dependencies found"
    else
        echo "⚠️  Check cargo-udeps.txt for details"
    fi
else
    echo "⚠️  cargo-udeps not installed. Run: cargo install cargo-udeps"
    echo "   Note: Requires nightly toolchain"
fi
echo ""

# Dependency Tree
echo "🌳 Dependency tree..."
echo "----------------------------------------"
echo "Generating dependency tree..."
cargo tree --depth 1 > cargo-tree-shallow.txt
echo "✅ Shallow tree: cargo-tree-shallow.txt"

cargo tree > cargo-tree-full.txt 2>&1
echo "✅ Full tree: cargo-tree-full.txt"
echo ""
echo "Direct dependencies:"
cargo tree --depth 1 | head -20
echo ""

# Duplicate Dependencies
echo "🔄 Checking for duplicate dependencies..."
echo "----------------------------------------"
cargo tree --duplicates > cargo-duplicates.txt 2>&1 || echo "✅ No duplicate dependencies"
if [ -s cargo-duplicates.txt ]; then
    echo "⚠️  Duplicate dependencies found:"
    cat cargo-duplicates.txt
else
    echo "✅ No duplicate dependencies"
fi
echo ""

# Build Size Analysis
echo "📦 Analyzing build artifacts..."
echo "----------------------------------------"
if [ -d "target/release" ]; then
    echo "Release build size:"
    du -sh target/release 2>/dev/null || echo "No release build found"
fi

if [ -d "target/debug" ]; then
    echo "Debug build size:"
    du -sh target/debug 2>/dev/null || echo "No debug build found"
fi
echo ""

# Dependency Count
echo "📈 Dependency statistics..."
echo "----------------------------------------"
DEPS=$(grep -A 1000 '^\[dependencies\]' Cargo.toml | grep -v '^\[' | grep '=' | wc -l || echo 0)
DEV_DEPS=$(grep -A 1000 '^\[dev-dependencies\]' Cargo.toml | grep -v '^\[' | grep '=' | wc -l || echo 0)
BUILD_DEPS=$(grep -A 1000 '^\[build-dependencies\]' Cargo.toml | grep -v '^\[' | grep '=' | wc -l || echo 0)

echo "Direct dependencies: $DEPS"
echo "Dev dependencies: $DEV_DEPS"
echo "Build dependencies: $BUILD_DEPS"
echo ""

TOTAL_CRATES=$(cargo tree --depth 1000 | grep -v '^[│ ├─└]' | wc -l)
echo "Total crates in dependency tree: $TOTAL_CRATES"
echo ""

# License Check
echo "⚖️  License compliance check..."
echo "----------------------------------------"
if command -v cargo-license &> /dev/null; then
    cargo-license --json > cargo-licenses.json 2>&1
    echo "✅ License report generated: cargo-licenses.json"
    echo ""
    cargo-license | head -30
else
    echo "⚠️  cargo-license not installed. Run: cargo install cargo-license"
fi
echo ""

# Feature Analysis
echo "🎯 Feature analysis..."
echo "----------------------------------------"
if grep -q '^\[features\]' Cargo.toml; then
    echo "Available features:"
    grep -A 100 '^\[features\]' Cargo.toml | grep -v '^\[' | grep '='
else
    echo "No optional features defined"
fi
echo ""

# Check Cargo.lock
echo "🔒 Cargo.lock status..."
echo "----------------------------------------"
if [ -f "Cargo.lock" ]; then
    echo "✅ Cargo.lock present (good for reproducible builds)"
    echo "   Last modified: $(stat -c %y Cargo.lock 2>/dev/null || stat -f %Sm Cargo.lock)"
else
    echo "⚠️  Cargo.lock not found. Run: cargo build"
fi
echo ""

echo "========================================"
echo "Audit Complete!"
echo "========================================"
echo ""
echo "📄 Reports generated:"
[ -f "cargo-audit.json" ] && echo "   - cargo-audit.json"
[ -f "cargo-tree-shallow.txt" ] && echo "   - cargo-tree-shallow.txt"
[ -f "cargo-tree-full.txt" ] && echo "   - cargo-tree-full.txt"
[ -f "cargo-duplicates.txt" ] && echo "   - cargo-duplicates.txt"
[ -f "cargo-licenses.json" ] && echo "   - cargo-licenses.json"
echo ""
echo "💡 Next steps:"
echo "   1. Review vulnerabilities: cargo audit"
echo "   2. Update dependencies: cargo update"
echo "   3. Check for breaking changes before updating"
echo "   4. Remove unused dependencies from Cargo.toml"
echo "   5. Consider using workspace to reduce duplicate dependencies"

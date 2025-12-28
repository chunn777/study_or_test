#!/bin/bash

# Dependency Audit Script
# Automatically detects project type and runs appropriate dependency audits

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Dependency Audit Tool${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Track if any project type was found
FOUND_PROJECT=false

# Check for Node.js/npm project
if [ -f "package.json" ]; then
    FOUND_PROJECT=true
    echo -e "${GREEN}✓ Found Node.js project${NC}"
    echo ""

    if command_exists npm; then
        echo -e "${YELLOW}Running npm audit...${NC}"
        npm audit || echo -e "${RED}✗ Vulnerabilities found!${NC}"
        echo ""

        echo -e "${YELLOW}Checking for outdated packages...${NC}"
        npm outdated || echo -e "${YELLOW}⚠ Some packages are outdated${NC}"
        echo ""

        if command_exists npx; then
            echo -e "${YELLOW}Checking for unused dependencies...${NC}"
            npx depcheck || true
            echo ""
        fi
    else
        echo -e "${RED}✗ npm not found. Install Node.js to run audits.${NC}"
    fi
fi

# Check for Python project
if [ -f "requirements.txt" ] || [ -f "Pipfile" ] || [ -f "pyproject.toml" ]; then
    FOUND_PROJECT=true
    echo -e "${GREEN}✓ Found Python project${NC}"
    echo ""

    if command_exists pip; then
        echo -e "${YELLOW}Checking for outdated packages...${NC}"
        pip list --outdated || true
        echo ""

        if command_exists safety; then
            echo -e "${YELLOW}Running safety check for vulnerabilities...${NC}"
            safety check || echo -e "${RED}✗ Vulnerabilities found!${NC}"
            echo ""
        else
            echo -e "${YELLOW}⚠ 'safety' not installed. Run: pip install safety${NC}"
        fi
    else
        echo -e "${RED}✗ pip not found. Install Python to run audits.${NC}"
    fi

    if [ -f "Pipfile" ] && command_exists pipenv; then
        echo -e "${YELLOW}Running pipenv check...${NC}"
        pipenv check || echo -e "${RED}✗ Issues found!${NC}"
        echo ""
    fi
fi

# Check for Ruby project
if [ -f "Gemfile" ]; then
    FOUND_PROJECT=true
    echo -e "${GREEN}✓ Found Ruby project${NC}"
    echo ""

    if command_exists bundle; then
        echo -e "${YELLOW}Checking for outdated gems...${NC}"
        bundle outdated || true
        echo ""

        if command_exists bundle-audit; then
            echo -e "${YELLOW}Running bundle-audit...${NC}"
            bundle-audit check --update || echo -e "${RED}✗ Vulnerabilities found!${NC}"
            echo ""
        else
            echo -e "${YELLOW}⚠ 'bundle-audit' not installed. Run: gem install bundler-audit${NC}"
        fi
    else
        echo -e "${RED}✗ bundler not found. Install Ruby bundler to run audits.${NC}"
    fi
fi

# Check for Go project
if [ -f "go.mod" ]; then
    FOUND_PROJECT=true
    echo -e "${GREEN}✓ Found Go project${NC}"
    echo ""

    if command_exists go; then
        echo -e "${YELLOW}Checking for available updates...${NC}"
        go list -m -u all || true
        echo ""

        echo -e "${YELLOW}Tidying go.mod...${NC}"
        go mod tidy
        echo ""

        if command_exists govulncheck; then
            echo -e "${YELLOW}Running govulncheck for vulnerabilities...${NC}"
            govulncheck ./... || echo -e "${RED}✗ Vulnerabilities found!${NC}"
            echo ""
        else
            echo -e "${YELLOW}⚠ 'govulncheck' not installed. Run: go install golang.org/x/vuln/cmd/govulncheck@latest${NC}"
        fi
    else
        echo -e "${RED}✗ go not found. Install Go to run audits.${NC}"
    fi
fi

# Check for Rust project
if [ -f "Cargo.toml" ]; then
    FOUND_PROJECT=true
    echo -e "${GREEN}✓ Found Rust project${NC}"
    echo ""

    if command_exists cargo; then
        if command_exists cargo-outdated; then
            echo -e "${YELLOW}Checking for outdated crates...${NC}"
            cargo outdated || true
            echo ""
        else
            echo -e "${YELLOW}⚠ 'cargo-outdated' not installed. Run: cargo install cargo-outdated${NC}"
        fi

        if command_exists cargo-audit; then
            echo -e "${YELLOW}Running cargo audit...${NC}"
            cargo audit || echo -e "${RED}✗ Vulnerabilities found!${NC}"
            echo ""
        else
            echo -e "${YELLOW}⚠ 'cargo-audit' not installed. Run: cargo install cargo-audit${NC}"
        fi
    else
        echo -e "${RED}✗ cargo not found. Install Rust to run audits.${NC}"
    fi
fi

# Check for PHP project
if [ -f "composer.json" ]; then
    FOUND_PROJECT=true
    echo -e "${GREEN}✓ Found PHP project${NC}"
    echo ""

    if command_exists composer; then
        echo -e "${YELLOW}Checking for outdated packages...${NC}"
        composer outdated || true
        echo ""

        echo -e "${YELLOW}Running composer audit...${NC}"
        composer audit || echo -e "${RED}✗ Vulnerabilities found!${NC}"
        echo ""
    else
        echo -e "${RED}✗ composer not found. Install Composer to run audits.${NC}"
    fi
fi

# If no project type was found
if [ "$FOUND_PROJECT" = false ]; then
    echo -e "${YELLOW}⚠ No dependency files found in this directory.${NC}"
    echo -e "${YELLOW}  Looking for: package.json, requirements.txt, Gemfile, go.mod, Cargo.toml, composer.json${NC}"
    echo ""
    echo -e "${BLUE}This repository currently has no dependencies to audit.${NC}"
    echo -e "${BLUE}See DEPENDENCY_AUDIT.md for recommendations when you add dependencies.${NC}"
fi

echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Audit Complete${NC}"
echo -e "${BLUE}========================================${NC}"

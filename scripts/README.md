# Dependency Audit Scripts

This directory contains automated audit scripts for different package managers.

## Quick Start

### Node.js (npm)
```bash
./scripts/audit-npm.sh
```

### Python (pip)
```bash
./scripts/audit-python.sh
```

### Rust (Cargo)
```bash
./scripts/audit-cargo.sh
```

## Prerequisites

### For Node.js
```bash
npm install -g depcheck license-checker
```

### For Python
```bash
pip install pip-audit safety pip-licenses pipdeptree
```

### For Rust
```bash
cargo install cargo-audit cargo-outdated cargo-license
# For cargo-udeps (optional, requires nightly)
rustup toolchain install nightly
cargo install cargo-udeps
```

## What Each Script Does

### audit-npm.sh
- Runs `npm audit` for security vulnerabilities
- Checks for outdated packages
- Detects unused dependencies
- Analyzes package sizes
- Verifies license compliance
- Generates JSON reports

**Output Files:**
- `npm-audit.json` - Security audit results
- `depcheck-report.json` - Unused dependencies

### audit-python.sh
- Runs `pip-audit` and `safety` for vulnerabilities
- Checks for outdated packages
- Generates dependency tree
- Analyzes package sizes
- Verifies license compliance
- Validates requirements.txt pinning

**Output Files:**
- `pip-audit.json` - Security audit results
- `safety-report.json` - Alternative security scan
- `pipdeptree-report.txt` - Dependency tree
- `licenses.md` - License information

### audit-cargo.sh
- Runs `cargo audit` for vulnerabilities
- Checks for outdated dependencies
- Detects unused dependencies (requires nightly)
- Finds duplicate dependencies
- Analyzes build sizes
- Verifies license compliance

**Output Files:**
- `cargo-audit.json` - Security audit results
- `cargo-tree-shallow.txt` - Top-level dependencies
- `cargo-tree-full.txt` - Complete dependency tree
- `cargo-duplicates.txt` - Duplicate crate versions
- `cargo-licenses.json` - License information

## Running All Audits

```bash
# Run all available audits
for script in ./scripts/audit-*.sh; do
    if [ -f "$script" ]; then
        echo "Running $script..."
        "$script"
        echo ""
    fi
done
```

## Automation

These scripts are also integrated into GitHub Actions:
- Automatic runs every Monday at 9 AM UTC
- Triggered on dependency file changes
- Manual execution via workflow dispatch

See `.github/workflows/dependency-audit.yml` for details.

## Interpreting Results

### Security Vulnerabilities

**Critical/High Severity:**
- Update immediately
- Check for breaking changes
- Test thoroughly
- Deploy ASAP

**Medium/Low Severity:**
- Plan update in next sprint
- Evaluate if code path is actually used
- Monitor for exploits

### Outdated Packages

**Major Version Behind:**
- Review changelog carefully
- Expect breaking changes
- Allocate time for migration
- Update dependencies first

**Minor/Patch Behind:**
- Usually safe to update
- Check for deprecations
- Update regularly

### Unused Dependencies

- Remove from package manifest
- Test to ensure nothing breaks
- Reduces bundle size
- Improves security posture

## Best Practices

1. **Run audits regularly** - At least weekly
2. **Act on critical issues** - Within 24 hours
3. **Keep dependencies updated** - Monthly maintenance
4. **Review before adding** - Evaluate necessity
5. **Use lock files** - Ensure reproducibility
6. **Monitor automatically** - Let CI/CD handle it

## Troubleshooting

### Script won't run
```bash
# Make sure it's executable
chmod +x ./scripts/audit-*.sh

# Check for correct interpreter
head -1 ./scripts/audit-npm.sh  # Should show #!/bin/bash
```

### Missing tools
```bash
# Check what's installed
which npm depcheck license-checker
which pip pip-audit safety
which cargo cargo-audit

# Install missing tools (see Prerequisites above)
```

### Permission denied
```bash
# Run with explicit bash
bash ./scripts/audit-npm.sh
```

## Integration with CI/CD

### Local Pre-commit Hook
```bash
#!/bin/bash
# .git/hooks/pre-commit

if [ -f "package.json" ]; then
    echo "Running npm audit..."
    npm audit --audit-level=high || exit 1
fi
```

### GitLab CI Example
```yaml
audit:
  stage: test
  script:
    - ./scripts/audit-npm.sh
  artifacts:
    reports:
      dependency_scanning: npm-audit.json
```

### Jenkins Example
```groovy
stage('Dependency Audit') {
    steps {
        sh './scripts/audit-npm.sh'
        archiveArtifacts artifacts: '*-audit*.json'
    }
}
```

## Contributing

To add support for a new package manager:

1. Create `audit-<ecosystem>.sh`
2. Follow the existing script structure
3. Include all relevant checks
4. Generate JSON reports
5. Update this README
6. Add to GitHub Actions workflow

## License

These scripts are part of the study_or_test repository.

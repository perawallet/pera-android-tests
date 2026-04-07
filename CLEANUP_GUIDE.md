# Useless Files Prevention Guide

## How to Prevent Extra Files

### 1. Git Ignore Setup
Add to `.gitignore` in both projects:
```
# Python cache files
__pycache__/
*.pyc
*.pyo
*.pyd

# Development files
*.log
*.tmp
*.bak
*~
.DS_Store

# Test development files
TEST_*.robot
WORKING_*.robot
SIMPLE_*.robot
KEYWORD_*.robot

# Disabled folders
Disabled/
```

### 2. Development Workflow Rules
- **Never commit** files with prefixes: `TEST_`, `WORKING_`, `SIMPLE_`, `KEYWORD_`
- **Use feature branches** for development, not temporary files
- **Delete** temporary test files immediately after use
- **Move** unused features to `Disabled/` only if planning to restore

### 3. Regular Cleanup Schedule
- **Before commits**: Run `./cleanup.sh`
- **Weekly**: Full cleanup of development files
- **Monthly**: Review and remove unused test files

### 4. IDE Configuration
- **Exclude** `__pycache__/` from project view
- **Set up** automatic cleanup on save
- **Configure** git hooks to prevent committing useless files

### 5. Team Guidelines
- **Review** all new files before committing
- **Ask**: "Is this file needed for production?"
- **Clean up** after feature development is complete

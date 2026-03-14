# CLAUDE.md - AI Assistant Guide for well-architected-tool

## Project Overview

**well-architected-tool** is a Python-based project (currently in early setup phase).

### Current State
- **Stage**: Initial repository setup
- **Language**: Python
- **Primary Files**: README.md, .gitignore
- **Dependencies**: Not yet defined

---

## Codebase Structure

### Current Layout
```
well-architected-tool/
├── .git/               # Git repository data
├── .gitignore          # Python-focused gitignore
└── README.md           # Project readme
```

### Expected Structure (As Project Develops)
```
well-architected-tool/
├── src/                # Main source code directory
│   └── well_architected_tool/  # Main package
│       ├── __init__.py
│       ├── core/       # Core functionality
│       ├── utils/      # Utility functions
│       └── cli/        # CLI interface (if applicable)
├── tests/              # Test suite
│   ├── unit/           # Unit tests
│   ├── integration/    # Integration tests
│   └── conftest.py     # Pytest configuration
├── docs/               # Documentation
├── scripts/            # Development/deployment scripts
├── .gitignore          # Git ignore rules
├── README.md           # Project overview
├── CLAUDE.md           # This file - AI assistant guide
├── pyproject.toml      # Python project configuration (recommended)
├── requirements.txt    # OR requirements files
├── setup.py            # OR setup.py for packaging
└── .python-version     # Python version specification (optional)
```

---

## Development Workflows

### Environment Setup

#### 1. Python Version
- **Check for `.python-version`** file to determine required Python version
- If not present, use Python 3.8+ (verify with maintainers for specific version)

#### 2. Virtual Environment
Always use a virtual environment:
```bash
# Using venv (standard library)
python -m venv venv
source venv/bin/activate  # Linux/Mac
# or
.\venv\Scripts\activate   # Windows

# Using UV (modern, faster)
uv venv
source .venv/bin/activate

# Using Poetry
poetry install
poetry shell
```

#### 3. Dependency Management
Check for dependency management tools in this order:
1. **pyproject.toml** with Poetry/PDM/Hatch/UV
2. **requirements.txt** or **requirements/*.txt**
3. **setup.py** for installable packages

Install dependencies:
```bash
# If using pyproject.toml + poetry
poetry install

# If using pyproject.toml + uv
uv pip install -e .

# If using requirements.txt
pip install -r requirements.txt

# If using setup.py
pip install -e .
```

### Testing

#### Running Tests
```bash
# If using pytest (most common)
pytest

# With coverage
pytest --cov=src --cov-report=term-missing

# Specific test file
pytest tests/test_specific.py

# With verbose output
pytest -v

# If using unittest
python -m unittest discover
```

#### Test Organization
- **Unit tests**: `tests/unit/` - Test individual functions/classes
- **Integration tests**: `tests/integration/` - Test component interactions
- **Fixtures**: Use `conftest.py` for shared pytest fixtures

### Code Quality

#### Linting and Formatting
Check for configuration files to determine tools:
- **Ruff**: `.ruff.toml` or `pyproject.toml` [ruff] section (modern, fast)
- **Black**: `pyproject.toml` [tool.black]
- **Flake8**: `.flake8` or `setup.cfg`
- **isort**: `.isort.cfg` or `pyproject.toml`
- **mypy**: `mypy.ini` or `pyproject.toml` [tool.mypy]

Common commands:
```bash
# Ruff (linting + formatting)
ruff check .
ruff format .

# Black (formatting)
black .

# Flake8 (linting)
flake8 src/ tests/

# isort (import sorting)
isort .

# mypy (type checking)
mypy src/
```

### Git Workflow

#### Branch Naming
- Feature branches: `feature/description` or `claude/description-{session-id}`
- Bug fixes: `fix/description`
- Documentation: `docs/description`
- **AI Assistant branches**: Must start with `claude/` and end with matching session ID

#### Commit Messages
Follow conventional commit format:
```
<type>: <description>

[optional body]

[optional footer]
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `refactor`: Code refactoring
- `test`: Adding/updating tests
- `chore`: Maintenance tasks
- `perf`: Performance improvements

Examples:
```
feat: add chromium browser automation support

fix: resolve timeout issue in page loading

docs: update installation instructions
```

#### Pre-commit Hooks
If `.pre-commit-config.yaml` exists, install hooks:
```bash
pre-commit install
pre-commit run --all-files  # Test all hooks
```

---

## Key Conventions

### Python Code Style

#### General Guidelines
1. **PEP 8 Compliance**: Follow PEP 8 style guide
2. **Line Length**: 88 characters (Black default) or 79 (PEP 8)
3. **Imports**: Group into stdlib, third-party, local (use isort)
4. **Type Hints**: Use type hints for function signatures (Python 3.8+ syntax)
5. **Docstrings**: Use Google or NumPy style docstrings

#### Example Code Style
```python
"""Module docstring describing purpose."""

from typing import Optional, List
import os
from pathlib import Path

from third_party_lib import SomeClass

from well_architected_tool.core import utils


def process_data(
    input_path: Path,
    output_path: Optional[Path] = None,
    verbose: bool = False
) -> List[str]:
    """Process data from input file.

    Args:
        input_path: Path to input file
        output_path: Optional path for output (defaults to input_path)
        verbose: Enable verbose logging

    Returns:
        List of processed items

    Raises:
        FileNotFoundError: If input_path doesn't exist
    """
    if not input_path.exists():
        raise FileNotFoundError(f"Input file not found: {input_path}")

    # Implementation
    results = []
    return results


class DataProcessor:
    """Handles data processing operations.

    Attributes:
        config: Configuration dictionary
        verbose: Verbose mode flag
    """

    def __init__(self, config: dict, verbose: bool = False) -> None:
        """Initialize processor.

        Args:
            config: Configuration parameters
            verbose: Enable verbose output
        """
        self.config = config
        self.verbose = verbose
```

### File Organization

#### Module Structure
- Use `__init__.py` to expose public API
- Keep related functionality together
- Avoid circular imports
- One class per file for large classes

#### Naming Conventions
- **Files/Modules**: `lowercase_with_underscores.py`
- **Classes**: `PascalCase`
- **Functions/Variables**: `lowercase_with_underscores`
- **Constants**: `UPPERCASE_WITH_UNDERSCORES`
- **Private**: Prefix with single underscore `_private_function`

### Error Handling
- Use specific exceptions over generic `Exception`
- Create custom exceptions in `exceptions.py`
- Log errors appropriately
- Provide helpful error messages

---

## AI Assistant Guidelines

### When Working on This Codebase

#### 1. Initial Assessment
Before making changes:
- [ ] Read existing code to understand patterns
- [ ] Check for configuration files (pyproject.toml, setup.py, etc.)
- [ ] Identify testing framework (pytest, unittest)
- [ ] Review .gitignore to understand what's excluded

#### 2. Code Changes
When implementing features:
- [ ] **Read before editing**: Always read files before modifying
- [ ] **Follow existing patterns**: Match the codebase's existing style
- [ ] **Add tests**: Write tests for new functionality
- [ ] **Update documentation**: Update docstrings and relevant docs
- [ ] **Type hints**: Add type hints to new functions
- [ ] **No over-engineering**: Keep solutions simple and focused

#### 3. Testing Requirements
Before committing:
- [ ] Run the test suite and ensure all tests pass
- [ ] Add tests for new features or bug fixes
- [ ] Verify code quality tools pass (if configured)
- [ ] Check that imports are properly organized

#### 4. Git Operations
When committing:
- [ ] Work on the designated branch (claude/*)
- [ ] Write clear, conventional commit messages
- [ ] Don't commit sensitive data (.env files, credentials)
- [ ] Don't commit generated files (check .gitignore)
- [ ] Push to correct branch with `git push -u origin <branch-name>`

#### 5. Common Pitfalls to Avoid
- ❌ Don't add features not explicitly requested
- ❌ Don't refactor unrelated code
- ❌ Don't add unnecessary abstractions
- ❌ Don't skip type hints on new code
- ❌ Don't commit without running tests
- ❌ Don't modify .gitignore without good reason
- ❌ Don't hardcode file paths (use Path objects)
- ❌ Don't ignore linter warnings

#### 6. Security Considerations
- Validate all external input
- Avoid command injection (use subprocess with lists, not strings)
- Don't log sensitive information
- Use secure defaults
- Check for OWASP Top 10 vulnerabilities

#### 7. File Reading Strategy
For this codebase, use this approach:
```
1. Use Glob to find relevant files by pattern
2. Use Grep to search for specific code patterns
3. Use Read to examine file contents
4. Use Edit for targeted changes (preferred over Write)
```

---

## Project-Specific Notes

### Project Name: well-architected-tool
The name suggests this project may involve:
- Chromium browser automation
- Web scraping or testing
- Browser extension development
- Performance testing
- Or other Chromium-related functionality

**Note for AI Assistants**: As this project develops, update this section with:
- Specific architecture decisions
- External dependencies and why they were chosen
- Performance considerations
- Known limitations
- Deployment procedures

---

## Configuration Files Reference

### Expected Configuration Files

| File | Purpose | Priority |
|------|---------|----------|
| `pyproject.toml` | Modern Python project config | ⭐⭐⭐ |
| `setup.py` | Legacy package setup | ⭐⭐ |
| `requirements.txt` | Dependency list | ⭐⭐ |
| `.python-version` | Python version pinning | ⭐ |
| `pytest.ini` | Pytest configuration | ⭐ |
| `.pre-commit-config.yaml` | Pre-commit hooks | ⭐ |
| `mypy.ini` | Type checking config | ⭐ |
| `.ruff.toml` | Ruff linter/formatter | ⭐ |

---

## Quick Reference Commands

### Development
```bash
# Setup
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt  # or equivalent

# Testing
pytest
pytest -v --cov

# Code Quality
ruff check .
ruff format .
mypy src/

# Run (update as project develops)
python -m well_architected_tool
# or
python src/main.py
```

### Git
```bash
# Status
git status
git diff

# Commit
git add .
git commit -m "type: description"
git push -u origin claude/feature-name-{session-id}

# Branches
git branch -a
git checkout -b claude/new-feature-{session-id}
```

---

## Updates and Maintenance

### Keeping This Document Current
This CLAUDE.md file should be updated when:
- Project structure changes significantly
- New tools or frameworks are adopted
- Coding conventions are established/changed
- New deployment procedures are added
- Common issues/solutions are identified

**Last Updated**: 2026-01-08
**Status**: Initial creation - project in setup phase

---

## Additional Resources

### Python Resources
- [PEP 8 Style Guide](https://peps.python.org/pep-0008/)
- [Python Packaging Guide](https://packaging.python.org/)
- [Type Hints (PEP 484)](https://peps.python.org/pep-0484/)

### Tools Documentation
- [pytest](https://docs.pytest.org/)
- [Ruff](https://docs.astral.sh/ruff/)
- [Poetry](https://python-poetry.org/docs/)
- [UV](https://docs.astral.sh/uv/)

### Git
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Git Best Practices](https://git-scm.com/book/en/v2)

---

## Questions or Issues?

If you're an AI assistant and encounter:
- Ambiguous requirements → Use AskUserQuestion tool
- Need for architectural decisions → Consider using EnterPlanMode
- Multiple valid approaches → Present options to user
- Unclear conventions → Follow this guide or ask user

For human developers:
- Check the README.md for project-specific information
- Review existing code for established patterns
- Ask project maintainers for clarification

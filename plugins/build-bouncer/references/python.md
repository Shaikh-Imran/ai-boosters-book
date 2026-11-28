# Python

| Task | Command |
|---|---|
| Install | `pip install -q -r requirements.txt` (or `uv sync -q`, `poetry install -q`) |
| Test | `pytest -q --no-header -p no:warnings --tb=short -rfE` |
| Lint/type | `ruff check --quiet .`, `mypy --no-error-summary .` |
| Build | `python -m build 2>&1 \| grep -iE 'error'` |
| Clean | `find . -name __pycache__ -type d -prune -exec rm -rf {} +` and remove `build/ dist/ *.egg-info` only if the caller asked |
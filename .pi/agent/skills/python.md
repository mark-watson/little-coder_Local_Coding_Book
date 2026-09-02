---
name: python
description: Optimizations for headless Python tool execution.
---

# Skill: Python Execution via uv

You are working in a Python codebase. Use one runner per project and never touch the global interpreter.

## Tool Invariants
- **Project detection:** If `pyproject.toml` or `uv.lock` exists in the root, run everything through uv:
  `uv run python <path-to-file>.py`
- **Fresh projects:** If no project files exist, create a local env and test runner:
  `python3 -m venv .venv && uv run pytest -q`
- **Unit Testing:** Run the suite quietly before declaring done:
  `uv run pytest -q`
- **Dependencies:** Add packages through the project manager so locks stay correct:
  `uv add <package>`

## Rules
1. Never install packages globally with bare `pip install`. Use `uv add` or the local `.venv`.
2. Never guess between `pip`, `conda`, and `uv`. Check the root for `pyproject.toml`, `uv.lock`, `requirements.txt`, or `environment.yml` first, then commit to one runner for the session.
3. Always rerun `uv run pytest -q` after writing new code or adding a dependency. Extend tool timeout flags to 120 seconds for install operations.

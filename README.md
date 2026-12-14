# Mise (working name)

AI ops copilot for single-site independent cafés: forecasts tomorrow's demand by the hour as ranges, turns it into staffing and prep suggestions, and explains every recommendation in plain English.

**Status:** scaffolding only. See [PROJECT.md](PROJECT.md) for the product definition and [docs/PLAN.md](docs/PLAN.md) for the build plan.

## Quickstart

Requires [uv](https://docs.astral.sh/uv/) and Docker.

```bash
uv sync                                         # install deps
uv run pytest                                   # tests
uv run ruff check . && uv run mypy              # lint + types
uv run uvicorn mise.api.main:app --reload       # API on :8000
docker compose up --build                       # same, in Docker
```

A `Makefile` wraps these (`make test`, `make lint`, ...) on Linux/macOS/WSL.

.PHONY: setup test lint format dev docker-build docker-up backtest evals

setup:  ## install deps (incl. dev group)
	uv sync

test:
	uv run pytest

lint:
	uv run ruff check .
	uv run ruff format --check .
	uv run mypy

format:
	uv run ruff check --fix .
	uv run ruff format .

dev:  ## API with reload (web added in March)
	uv run uvicorn sconni.api.main:app --reload

docker-build:
	docker build -t sconni:dev .

docker-up:
	docker compose up --build

backtest:
	@echo "not implemented yet (January milestone)" && exit 1

evals:
	@echo "not implemented yet (March milestone)" && exit 1

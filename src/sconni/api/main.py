"""FastAPI application entry point."""

from fastapi import FastAPI

from sconni import __version__

app = FastAPI(title="Sconni", version=__version__)


@app.get("/health")
def health() -> dict[str, str]:
    """Liveness check used by Docker and the deploy platform."""
    return {"status": "ok", "version": __version__}

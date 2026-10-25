#!/bin/zsh

set -euo pipefail
cd "${0:A:h}"

uv sync --extra dev
exec uv run uvicorn mk_backend.main:app --reload --host 0.0.0.0 --port 8000 --log-config log_config.json "$@"

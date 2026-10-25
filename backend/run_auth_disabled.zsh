#!/bin/zsh

set -euo pipefail
cd "${0:A:h}"

uv sync --extra dev

export AUTH_DISABLED=true

# TODO: Open in browser automatically
( sleep 1; open "http://127.0.0.1:8001/graphql" ) &

exec uv run uvicorn mk_backend.main:app --reload --host 0.0.0.0 --port 8001 --log-config log_config.json "$@"

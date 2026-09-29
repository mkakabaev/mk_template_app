#!/bin/zsh

set -euo pipefail
cd "${0:A:h}"

pwd

if [[ ! -x .venv/bin/uvicorn ]]; then
  python3 -m venv .venv
  .venv/bin/pip install -e ".[dev]"
fi

export AUTH_DISABLED=true

( sleep 1; open "http://127.0.0.1:8001/graphql" ) &

exec .venv/bin/uvicorn mk_backend.main:app --reload --host 127.0.0.1 --port 8001 --log-config log_config.json "$@"

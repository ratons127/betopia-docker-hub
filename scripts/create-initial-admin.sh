#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
env_file="${repo_root}/.env"

if [[ ! -f "${env_file}" ]]; then
  echo ".env not found. Copy .env.example to .env and edit it first." >&2
  exit 1
fi

set -a
source "${env_file}"
set +a

docker exec quay bash -lc "PYTHONPATH=/quay-registry python - <<'PY'
from app import app
from data import model

username = '${QUAY_ADMIN_USERNAME}'
password = '${QUAY_ADMIN_PASSWORD}'
email = '${QUAY_ADMIN_EMAIL}'

with app.app_context():
    existing = model.user.get_user(username)
    if existing is not None:
        print('EXISTS')
    else:
        user = model.user.create_user(username, password, email, auto_verify=True, email_required=False)
        print(f'CREATED:{user.username}')
PY"


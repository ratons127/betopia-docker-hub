#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
env_file="${repo_root}/.env"
template="${repo_root}/quay/config.yaml.template"
output="${repo_root}/quay/config.yaml"
nginx_template="${repo_root}/nginx/hub.betopialimited.com.conf.template"
nginx_output="${repo_root}/nginx/hub.betopialimited.com.conf"

if [[ ! -f "${env_file}" ]]; then
  echo ".env not found. Copy .env.example to .env and edit it first." >&2
  exit 1
fi

set -a
source "${env_file}"
set +a

python3 - <<'PY' "${template}" "${output}" "${nginx_template}" "${nginx_output}"
import pathlib
import sys
import os

template = pathlib.Path(sys.argv[1]).read_text()
output = pathlib.Path(sys.argv[2])
nginx_template = pathlib.Path(sys.argv[3]).read_text()
nginx_output = pathlib.Path(sys.argv[4])

keys = [
    "QUAY_LOGO_URL",
    "QUAY_REDIS_PASSWORD",
    "QUAY_DATABASE_SECRET_KEY",
    "QUAY_POSTGRES_USER",
    "QUAY_POSTGRES_PASSWORD",
    "QUAY_POSTGRES_DB",
    "QUAY_REGISTRY_TITLE",
    "QUAY_REGISTRY_TITLE_SHORT",
    "QUAY_SECRET_KEY",
    "QUAY_SERVER_HOSTNAME",
    "QUAY_ADMIN_USERNAME",
    "QUAY_FAVICON_URL",
]

rendered = template
rendered_nginx = nginx_template
for key in keys:
    placeholder = f"__{key}__"
    value = os.environ[key]
    rendered = rendered.replace(placeholder, value)
    rendered_nginx = rendered_nginx.replace(placeholder, value)

output.write_text(rendered)
nginx_output.write_text(rendered_nginx)
PY

mkdir -p "${repo_root}/postgres/initdb"
cp "${repo_root}/postgres.init.sql" "${repo_root}/postgres/initdb/01-enable-pg-trgm.sql"

echo "Rendered:"
echo "  ${output}"
echo "  ${nginx_output}"


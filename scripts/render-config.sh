#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
env_file="${repo_root}/.env"
template="${repo_root}/quay/config.yaml.template"
output="${repo_root}/quay/config.yaml"
nginx_template="${repo_root}/nginx/hub.betopialimited.com.conf.template"
nginx_output="${repo_root}/nginx/hub.betopialimited.com.conf"
postgres_unit_template="${repo_root}/systemd/container-quay-postgres.service.template"
postgres_unit_output="${repo_root}/systemd/container-quay-postgres.service"
redis_unit_template="${repo_root}/systemd/container-quay-redis.service.template"
redis_unit_output="${repo_root}/systemd/container-quay-redis.service"
quay_unit_template="${repo_root}/systemd/container-quay.service.template"
quay_unit_output="${repo_root}/systemd/container-quay.service"

if [[ ! -f "${env_file}" ]]; then
  echo ".env not found. Copy .env.example to .env and edit it first." >&2
  exit 1
fi

set -a
source "${env_file}"
set +a

python3 - <<'PY' "${template}" "${output}" "${nginx_template}" "${nginx_output}" "${postgres_unit_template}" "${postgres_unit_output}" "${redis_unit_template}" "${redis_unit_output}" "${quay_unit_template}" "${quay_unit_output}"
import pathlib
import sys
import os

template = pathlib.Path(sys.argv[1]).read_text()
output = pathlib.Path(sys.argv[2])
nginx_template = pathlib.Path(sys.argv[3]).read_text()
nginx_output = pathlib.Path(sys.argv[4])
postgres_unit_template = pathlib.Path(sys.argv[5]).read_text()
postgres_unit_output = pathlib.Path(sys.argv[6])
redis_unit_template = pathlib.Path(sys.argv[7]).read_text()
redis_unit_output = pathlib.Path(sys.argv[8])
quay_unit_template = pathlib.Path(sys.argv[9]).read_text()
quay_unit_output = pathlib.Path(sys.argv[10])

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
rendered_postgres_unit = postgres_unit_template
rendered_redis_unit = redis_unit_template
rendered_quay_unit = quay_unit_template
for key in keys:
    placeholder = f"__{key}__"
    value = os.environ[key]
    rendered = rendered.replace(placeholder, value)
    rendered_nginx = rendered_nginx.replace(placeholder, value)
    rendered_postgres_unit = rendered_postgres_unit.replace(placeholder, value)
    rendered_redis_unit = rendered_redis_unit.replace(placeholder, value)
    rendered_quay_unit = rendered_quay_unit.replace(placeholder, value)

output.write_text(rendered)
nginx_output.write_text(rendered_nginx)
postgres_unit_output.write_text(rendered_postgres_unit)
redis_unit_output.write_text(rendered_redis_unit)
quay_unit_output.write_text(rendered_quay_unit)
PY

mkdir -p "${repo_root}/postgres/initdb"
cp "${repo_root}/postgres.init.sql" "${repo_root}/postgres/initdb/01-enable-pg-trgm.sql"

echo "Rendered:"
echo "  ${output}"
echo "  ${nginx_output}"
echo "  ${postgres_unit_output}"
echo "  ${redis_unit_output}"
echo "  ${quay_unit_output}"

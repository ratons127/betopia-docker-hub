# Betopia Docker Hub

This repository contains the sanitized infrastructure code for the Betopia-branded Project Quay deployment running behind Nginx and TLS.

## Stack

- Project Quay `3.16.2`
- PostgreSQL `15-alpine`
- Redis `7-alpine`
- Nginx reverse proxy with TLS termination

## What is included

- [docker-compose.yml](./docker-compose.yml)
- [quay/config.yaml.template](./quay/config.yaml.template)
- [nginx/hub.betopialimited.com.conf.template](./nginx/hub.betopialimited.com.conf.template)
- [nginx/static/betopia-title.js](./nginx/static/betopia-title.js)
- [scripts/render-config.sh](./scripts/render-config.sh)
- [scripts/create-initial-admin.sh](./scripts/create-initial-admin.sh)

## Security

Live secrets were intentionally removed before publishing this repo.

Do not commit:

- `.env`
- `quay/config.yaml`
- any runtime storage or database files

## Usage

1. Copy `.env.example` to `.env`.
2. Fill in your real passwords, secret keys, hostname, and admin credentials.
3. Render the Quay and Nginx configs:

```bash
./scripts/render-config.sh
```

4. Start the stack:

```bash
docker compose up -d
```

5. Create the initial Quay admin user:

```bash
./scripts/create-initial-admin.sh
```

## Notes

- The browser tab title is forced to `Betopia Limited • Images` because Quay’s frontend hardcodes the `• Quay` suffix in its SPA bundle.
- The favicon is handled at the Nginx layer.

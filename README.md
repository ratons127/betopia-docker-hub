# Betopia Quay on RHEL 9

This repository contains the sanitized infrastructure code for the Betopia-branded Project Quay deployment running on a single RHEL 9 host with Podman, systemd, Nginx, and TLS.

## Stack

- Project Quay `3.16.2`
- PostgreSQL `15-alpine`
- Redis `7-alpine`
- Podman-managed containers with systemd units
- Nginx reverse proxy with TLS termination

## What is included

- [quay/config.yaml.template](./quay/config.yaml.template)
- [nginx/hub.betopialimited.com.conf.template](./nginx/hub.betopialimited.com.conf.template)
- [nginx/static/betopia-title.js](./nginx/static/betopia-title.js)
- [systemd/container-quay-postgres.service.template](./systemd/container-quay-postgres.service.template)
- [systemd/container-quay-redis.service.template](./systemd/container-quay-redis.service.template)
- [systemd/container-quay.service.template](./systemd/container-quay.service.template)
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
3. Render the Quay config, Nginx config, and systemd unit files:

```bash
./scripts/render-config.sh
```

4. Install the rendered files on the host:

```bash
install -D -m 0644 quay/config.yaml /opt/quay/config/config.yaml
install -D -m 0644 nginx/hub.betopialimited.com.conf /etc/nginx/conf.d/hub.betopialimited.com.conf
install -D -m 0644 systemd/container-quay-postgres.service /etc/systemd/system/container-quay-postgres.service
install -D -m 0644 systemd/container-quay-redis.service /etc/systemd/system/container-quay-redis.service
install -D -m 0644 systemd/container-quay.service /etc/systemd/system/container-quay.service
```

5. Reload systemd and start the Quay services:

```bash
systemctl daemon-reload
systemctl enable --now container-quay-postgres.service container-quay-redis.service container-quay.service
systemctl reload nginx
```

6. Create the initial Quay admin user:

```bash
./scripts/create-initial-admin.sh
```

## Notes

- The browser tab title is forced to `Betopia Limited • Images` because Quay’s frontend hardcodes the `• Quay` suffix in its SPA bundle.
- The favicon is handled at the Nginx layer.
- The systemd unit templates are sanitized. Fill `.env` first, then render them before installation.

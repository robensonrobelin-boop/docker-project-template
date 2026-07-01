# Docker Project Template

Production-ready template for Docker-first projects with CI/CD, GHCR, and Dokploy deployment.

## Quick start

```bash
# Clone this template
gh repo create my-new-project --template robensonrobelin-boop/docker-project-template --clone
cd my-new-project

# Local dev
cp .env.example .env
docker compose up -d
```

## What's included

| File | Purpose |
|------|---------|
| `Dockerfile` | Generic multi-stage build (adapt for your stack) |
| `docker-compose.yml` | Local dev with Postgres + Redis |
| `docker-compose.prod.yml` | Production (image-based, Dokploy-ready) |
| `.github/workflows/ci.yml` | CI: test, build, push `:edge` to GHCR |
| `.github/workflows/release.yml` | Release: versioned images on git tag |
| `scripts/release.sh` | SemVer bump + tag + push |
| `.github/dependabot.yml` | Auto-update Docker base images + Actions |
| `.github/pull_request_template.md` | PR checklist |

## Workflow

```bash
# 1. Develop locally
docker compose up -d

# 2. Push to main → CI builds :edge image
git push origin main

# 3. Release a version
./scripts/release.sh patch   # v1.0.0 -> v1.0.1
./scripts/release.sh minor   # v1.0.1 -> v1.1.0
./scripts/release.sh major   # v1.1.0 -> v2.0.0
```

## CI/CD pipeline

```
git push main ──► CI tests ──► build image ──► push :edge to GHCR
                                                         │
                                                         ▼
                                                   Dokploy pulls :edge
                                                   (Tailscale-only)

git tag vX.Y.Z ──► Release workflow ──► push :vX.Y.Z + :latest to GHCR
                                              │
                                              ▼
                                        GitHub Release
                                        (auto changelog)
```

## Dokploy setup

1. Create a service in Dokploy pointing to this repo
2. Set `docker-compose.prod.yml` as the compose file
3. Set environment variables in Dokploy's env tab
4. Configure CI to call Dokploy API (see ci.yml deploy step)

## Security

- **Never commit `.env`** — it's in .gitignore
- **Dokploy is Tailscale-only** — no public endpoints
- **GHCR uses GITHUB_TOKEN** — no extra secrets needed for image push
- **Databases are internal** — only app port exposed

## Adapting for your stack

### Node.js (default)
The Dockerfile is pre-configured for Node.js. Adjust the build command.

### Python/FastAPI
Replace Dockerfile build stage with:
```dockerfile
FROM python:3.12-slim AS builder
RUN pip install --no-cache-dir uv
COPY pyproject.toml .
RUN uv pip install --system .
COPY . .
```

### PHP/Laravel
Replace Dockerfile with:
```dockerfile
FROM php:8.3-fpm-alpine
RUN docker-php-ext-install pdo pdo_pgsql
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
COPY . .
RUN composer install --no-dev --optimize-autoloader
```

### WordPress
Use an existing WordPress Docker image instead of building from scratch.

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial project template with Docker, CI/CD, and SemVer support

## [1.0.0] - 2026-07-01

### Added
- Multi-stage Dockerfile template
- docker-compose.yml for local dev (app + postgres + redis)
- docker-compose.prod.yml for production (image-based, Dokploy-ready)
- GitHub Actions CI workflow (test, build, push to GHCR)
- GitHub Actions Release workflow (versioned images + GitHub Releases)
- Dependabot configuration
- Semantic versioning script (scripts/release.sh)
- PR template
- .gitignore and .dockerignore

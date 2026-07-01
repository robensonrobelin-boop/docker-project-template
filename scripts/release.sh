#!/usr/bin/env bash
# Semantic versioning helper — creates a git tag and pushes it.
# Usage: ./scripts/release.sh patch|minor|major [--pre-release]
#
# This triggers the release.yml workflow which builds the versioned
# Docker image, pushes to GHCR, and creates a GitHub Release.
set -euo pipefail

if [ ! -d .git ]; then
  echo "ERROR: Not in a git repository" >&2
  exit 1
fi

BUMP="${1:-patch}"
PRE_RELEASE="${2:-}"

# Get latest tag
LATEST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "v0.0.0")
CURRENT=${LATEST_TAG#v}

IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT"

case "$BUMP" in
  major)  MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
  minor)  MINOR=$((MINOR + 1)); PATCH=0 ;;
  patch)  PATCH=$((PATCH + 1)) ;;
  *)      echo "Usage: $0 patch|minor|major [--pre-release]" >&2; exit 1 ;;
esac

if [ "$PRE_RELEASE" = "--pre-release" ]; then
  NEW_TAG="v${MAJOR}.${MINOR}.${PATCH}-rc.$(date +%Y%m%d%H%M%S)"
else
  NEW_TAG="v${MAJOR}.${MINOR}.${PATCH}"
fi

echo "Bumping: $LATEST_TAG -> $NEW_TAG"

# Create tag and push
git add -A
git commit -m "release: $NEW_TAG" || true
git tag "$NEW_TAG"
git push origin main --tags

echo ""
echo "Tag $NEW_TAG pushed. GitHub Actions will:"
echo "  1. Build Docker image with tag $NEW_TAG"
echo "  2. Push to ghcr.io/robensonrobelin-boop/<repo>:$NEW_TAG"
echo "  3. Create GitHub Release with auto-generated changelog"
echo ""
echo "Monitor: https://github.com/$(git remote get-url origin | sed 's/.*github.com[:/]//' | sed 's/.git//')/actions"

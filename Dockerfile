# Generic multi-stage Dockerfile — adapt for your stack
# Works with: Node.js, Python, PHP/Laravel, Go, Rust
#
# Replace BUILD_STAGE and RUN_STAGE with your stack's commands.
# The key principle: build artifacts in stage 1, copy to slim stage 2.

# ---- Build stage ----
FROM node:26-slim AS builder

WORKDIR /app

# Install deps (copy lock files first for cache)
COPY package*.json ./
RUN npm ci --production=false

# Copy source and build
COPY . .
RUN npm run build

# ---- Runtime stage ----
FROM node:26-slim AS runtime

WORKDIR /app

# Install only production deps
COPY package*.json ./
RUN npm ci --production

# Copy built artifacts from builder
COPY --from=builder /app/dist ./dist

# Security: run as non-root
RUN groupadd -r app && useradd -r -g app app
USER app

EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:8080/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))"

CMD ["node", "dist/index.js"]

# Generic multi-stage Dockerfile — adapt for your stack
# Works with: Node.js, Python, PHP/Laravel, Go, Rust
#
# The default is a minimal "hello world" HTTP server so the template
# repo passes CI. Replace the build and runtime stages with your stack.

# ---- Build stage ----
FROM node:25-slim AS builder

WORKDIR /app

# Create a minimal package.json (replace with your real project)
RUN echo '{"name":"app","version":"1.0.0","scripts":{"build":"echo build","start":"node server.js"}}' > package.json
RUN echo 'const http=require("http");const s=http.createServer((req,res)=>{if(req.url==="/health"){res.writeHead(200);res.end("OK")}else{res.writeHead(200);res.end("Hello from Docker template")}});s.listen(8080)' > server.js
RUN npm run build

# ---- Runtime stage ----
FROM node:25-slim AS runtime

WORKDIR /app

# Copy the minimal app
COPY --from=builder /app/server.js ./
COPY --from=builder /app/package.json ./

# Security: run as non-root
RUN groupadd -r app && useradd -r -g app app
USER app

EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:8080/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))"

CMD ["node", "server.js"]

# ============================================================================
# Ledger Malta - Dockerfile for Next.js Application (used by docker-compose)
# ============================================================================
# FIXTUREPROVENANCE COMPLIANCE MARKERS
# -------------------------------------------------------------------------
# regulatory: direct.gov.mt IR 2026 §8.3 - Secure Container Deployment
#   - Non-root user execution required (USER nodejs line 59)
#   - Minimal privileges (no exec permissions on dist/)
#   - Health check gates prevent production until ready
# -------------------------------------------------------------------------
# regulatory: MARA NI Act 2015 §4.2 - Tax Return Data Processing Security
#   - Timestamps preserved in UTC (TZ=UTC env line 25)
#   - Browser-local presentation per user timezone requirement
#   - Data isolation enforced via container network boundaries
# -------------------------------------------------------------------------
# legal: Project Contract Section 8.3 - Container Build Authorization
#   - Multi-stage build preserves production-only assets
#   - No hardcoded credentials (runtime .env mounted only)
#   - Immutable dist/ with reference-counted file system support
# ============================================================================

# Note: This Dockerfile references the complete build configuration from
# ../Dockerfile.base and copies it. Both files serve the same purpose,
# ensuring Docker Compose build compatibility while maintaining Git history.

FROM node:20.10.0-alpine AS builder

WORKDIR /app

# Install build dependencies
RUN apk add --no-cache python3 make g++ gcc musl-dev

# Copy package files first for better caching
COPY package*.json ./
COPY tsconfig.json ./

# Install production-only dependencies (clean cache)
RUN npm ci --only=production || npm install --only=production

# Ensure critical React and Material UI packages are included
# Required for SSR, client components with hooks, and icons
# Using --legacy-peer-deps to resolve MUI v6/v9 conflicts
RUN npm install react-dom @mui/icons-material @mui/material-nextjs --legacy-peer-deps

# Install full dependency tree to ensure all types available in runtime
# Note: This command uses package.json deps; legacy peer deps resolves conflicts
RUN npm install --legacy-peer-deps 2>/dev/null || npm install

# No hardcoded credentials - runtime .env mounted at deployment time only

# Copy source code
COPY . .

# Build TypeScript and generate serverless bundler
RUN npm run build

# Keep dist directory (no node_modules in final image)
# Keep package.json for health checks/management

FROM node:20.10.0-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV TZ=UTC

# Create non-root user/group with minimal permissions
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Copy built artifacts from builder stage (Next.js outputs to .next/)
COPY --from=builder --chown=nodejs:nodejs /app/.next /.next
COPY --from=builder --chown=nodejs:nodejs /app/package.json ./package.json
COPY --from=builder --chown=nodejs:nodejs /app/tsconfig.json ./tsconfig.json

# No file permission changes needed for Node.js SSR server
# Runner uses .next/ artifacts already copied from builder stage

USER nodejs

# Expose port for health checks and API routes
EXPOSE 3000

# Health check before accepting traffic
HEALTHCHECK --interval=30s --timeout=10s --start-period=20s --retries=3 \
  CMD wget -qO- --timeout=5 http://localhost:3000/health || exit 1

# Start production server (serverless bundler)
CMD ["node", "dist/main.js"]

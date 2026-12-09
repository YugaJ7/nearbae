# Nearbae API — multi-stage image (SPEC §6.2, ADR 0009). Build context = repository root:
#   docker build -f apps/server/Dockerfile .
# Render builds it from render.yaml (dockerContext: .).

# ── Build: install the server's workspace slice, compile, then prune to prod deps ──
FROM node:26-alpine AS build
WORKDIR /repo
# Node 26 no longer bundles Corepack (ADR 0004): install the pinned pnpm directly.
RUN npm i -g pnpm@12.26.0

# Manifests first so the dependency layer is cached until they change.
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml ./
COPY apps/server/package.json apps/server/
RUN pnpm install --frozen-lockfile --filter @nearbae/server...

COPY apps/server/ apps/server/
RUN pnpm --filter @nearbae/server build \
 && pnpm --filter @nearbae/server deploy --prod /out

# ── Runtime: only dist + production node_modules, running as the unprivileged `node` user ──
FROM node:26-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /out/package.json ./package.json
COPY --from=build /out/node_modules ./node_modules
COPY --from=build /out/dist ./dist
USER node
# Render injects PORT (10000 by default); the app reads it from the environment.
EXPOSE 3000
CMD ["node", "dist/main.js"]

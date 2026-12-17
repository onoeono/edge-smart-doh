FROM node:22-alpine AS builder
WORKDIR /build

COPY package.json package-lock.json ./
RUN npm ci

COPY tsconfig.json tsconfig.node.json tsconfig.tools.json wrangler.jsonc worker-configuration.d.ts ./
COPY src/ src/
COPY server/ server/
RUN npm run build:node

FROM node:22-alpine
WORKDIR /app

RUN mkdir -p /app/data && chown -R node:node /app
COPY --from=builder --chown=node:node /build/dist/node.mjs /app/node.mjs

USER node
EXPOSE 8787

ENV HOST=0.0.0.0 \
    PORT=8787 \
    CACHE_PERSIST_PATH=/app/data/cache.bin

CMD ["node", "/app/node.mjs"]

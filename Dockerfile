# syntax=docker/dockerfile:1

FROM node:22-bookworm-slim AS build

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# Prisma config requires DATABASE_URL even though generation does not connect to the DB.
RUN DATABASE_URL="postgresql://build:build@localhost:5432/build" npm run db:generate \
    && npm run build

FROM node:22-bookworm-slim AS runtime

ARG IMPORTAR_DATOS=false

ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    IMPORTAR_DATOS=$IMPORTAR_DATOS

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=build --chown=node:node /app/package.json /app/package-lock.json ./
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/prisma ./prisma
COPY --from=build --chown=node:node /app/bakup12nov.sql ./bakup12nov.sql
COPY --from=build --chown=node:node /app/prisma.config.ts ./prisma.config.ts
COPY --from=build --chown=node:node /app/server.ts ./server.ts
COPY --from=build --chown=node:node /app/src/lib/product-codes.ts ./src/lib/product-codes.ts
COPY --from=build --chown=node:node /app/src/server ./src/server
COPY --from=build --chown=node:node /app/src/generated/prisma ./src/generated/prisma
COPY --from=build --chown=node:node /app/dist ./dist

RUN mkdir -p /app/uploads && chown node:node /app/uploads

USER node

EXPOSE 3001

CMD ["sh", "-c", "npm run db:migrate:deploy && if [ \"$IMPORTAR_DATOS\" = \"true\" ]; then npm run db:seed; fi && exec ./node_modules/.bin/tsx server.ts"]

ARG BASEIMAGE=node:22-alpine
FROM ${BASEIMAGE} AS base
RUN apk update && apk upgrade && \
    apk add --no-cache openssl && \
    rm -rf /var/cache/apk/*
RUN npm install -g pnpm

FROM base AS build
COPY . /usr/src/app
WORKDIR /usr/src/app
RUN pnpm install --frozen-lockfile
RUN pnpm run -r build
RUN cd packages/server && pnpm prisma generate
RUN pnpm deploy --filter=agent-server --prod /prod/agent-server

# Runtime stage
FROM base AS agent-server
WORKDIR /prod/agent-server

EXPOSE 3000
CMD [ "pnpm", "start" ]


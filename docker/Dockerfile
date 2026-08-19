FROM node:22-bookworm-slim

WORKDIR /app

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.json tsconfig.base.json ./
COPY packages ./packages

RUN corepack enable && pnpm install --frozen-lockfile && pnpm build

ENV NODE_ENV=production
ENV AGENTE_PESSOAL_ENV=server

RUN useradd --create-home --uid 10001 agente && \
    mkdir -p /home/agente/.agente_pessoal && \
    chown -R agente:agente /app /home/agente

USER agente

ENTRYPOINT ["node", "/app/packages/core/dist/cli.js"]
CMD ["status"]

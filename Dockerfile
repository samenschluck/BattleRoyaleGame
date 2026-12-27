FROM node:24-bookworm-slim AS build
WORKDIR /arena
COPY . .
RUN npm ci --no-audit --no-fund && npm run build && npm prune --omit=dev --no-audit --no-fund

FROM node:24-bookworm-slim
WORKDIR /arena
ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000
COPY --from=build /arena/package.json ./
COPY --from=build /arena/node_modules ./node_modules
COPY --from=build /arena/dist/apps/server ./dist/apps/server
COPY --from=build /arena/dist/packages ./dist/packages
COPY --from=build /arena/apps/client/dist ./apps/client/dist
USER node
EXPOSE 3000
CMD ["node", "dist/apps/server/index.js"]

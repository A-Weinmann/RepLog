FROM node:26-bookworm-slim AS test
WORKDIR /app
COPY . ./server
RUN npm --prefix server test

FROM node:26-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production HOST=0.0.0.0 PORT=8787 DATA_DIR=/data
COPY --from=test /app/server/index.mjs ./server/index.mjs
COPY --from=test /app/server/domain ./server/domain
RUN mkdir -p /data && chown node:node /data /app
USER node
EXPOSE 8787
VOLUME ["/data"]
CMD ["node", "server/index.mjs"]

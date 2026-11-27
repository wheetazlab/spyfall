# Spyfall without Firebase: the local-server version (server.mjs keeps rooms in
# memory and syncs players over socket.io; the web app is built with
# VITE_NO_FIREBASE=true). Built for wheethome (github.com/wheetazlab/omni-talos-gitops).
#
# The build runs on the builder's own platform: the output (static files and
# pure-JavaScript node_modules) is the same for every architecture, so the
# final stage only copies files and needs no emulation.
FROM --platform=$BUILDPLATFORM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN VITE_NO_FIREBASE=true npx vite build --mode production \
 && npm prune --omit=dev --no-audit --no-fund

FROM node:22-alpine
ENV NODE_ENV=production PORT=3000
WORKDIR /app
COPY --from=build /app/package.json /app/server.mjs ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "server.mjs"]

# OpenCode built FROM SOURCE (github.com/anomalyco/opencode) instead of the npm package,
# bundled with OpenChamber for the web UI. They are coupled over localhost HTTP, so one container.
#
# The upstream repo is a bun monorepo; packages/cli/script/build.ts produces a compiled binary.
# It insists on a prebuilt Rune web bundle unless told otherwise, so the build is headless
# (--skip-web-ui): the UI is OpenChamber, not the bundled desktop web app.
FROM oven/bun:1.4.4 AS build
ARG OPENCODE_REPO=https://github.com/anomalyco/opencode.git
# pinned: reproducible builds; bump deliberately
ARG OPENCODE_REF=6208e25094c57e32fe6e796e2cce1a9d94a9d461
RUN apt-get update && apt-get install -y --no-install-recommends \
      git ca-certificates curl unzip python3 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git clone --filter=blob:none "$OPENCODE_REPO" . && git checkout "$OPENCODE_REF"
RUN bun install --frozen-lockfile
WORKDIR /src/packages/cli
# Full builds compile six platform variants and download a ~50 MB asset bundle; inside a Coolify
# build container that download repeatedly stalled the deployment. We only ever run linux-x64, so:
#   --single                build just this platform
#   --skip-web-ui           OpenChamber is the UI, the Rune web bundle is not needed
#   --skip-ripgrep          ripgrep comes from apt in the runtime image instead of being downloaded
# OPENCODE_VERSION must be set or the binary stamps 0.0.0-detached-<ts>, which OpenChamber rejects
# as older than 2.0.20.
COPY build-opencode.sh /usr/local/bin/build-opencode.sh
RUN chmod 755 /usr/local/bin/build-opencode.sh && /usr/local/bin/build-opencode.sh

FROM node:22-slim
USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git ripgrep procps && rm -rf /var/lib/apt/lists/*
# compiled CLI from the source build
COPY --from=build /src/packages/cli/dist/cli-linux-x64/bin/opencode /usr/local/bin/opencode
RUN chmod 755 /usr/local/bin/opencode && ln -sf /usr/local/bin/opencode /usr/local/bin/opencode2 \
 && opencode --version
# OpenChamber pins the @opencode/client + schema libraries it talks to the API with. 2.1.0 pinned
# 2.0.21 while the server here is 2.7.0 — three minors of drift, and its About page reports the
# client version, which reads as "the UI is on 2.0.21". Install into a real package dir so npm
# overrides apply, and force the client/schema to the server's own version.
ARG OPENCHAMBER_VERSION=2.12.1
ARG OPENCODE_CLIENT_VERSION=2.7.0
RUN mkdir -p /opt/oc && cd /opt/oc \
 && printf '{"name":"oc-host","private":true,"dependencies":{"@openchamber/web":"%s"},"overrides":{"@opencode/client":"%s","@opencode/schema":"%s"}}' \
      "$OPENCHAMBER_VERSION" "$OPENCODE_CLIENT_VERSION" "$OPENCODE_CLIENT_VERSION" > package.json \
 && npm install --omit=dev --no-audit --no-fund --loglevel=error \
 && node -e "const g=p=>{try{return require(p).version}catch(e){return null}};console.log('[build] openchamber', g('/opt/oc/node_modules/@openchamber/web/package.json'), '| client', g('/opt/oc/node_modules/@opencode/client/package.json') || g('/opt/oc/node_modules/@openchamber/web/node_modules/@opencode/client/package.json') || 'nested/unknown')" \
 && ln -sf /opt/oc/node_modules/.bin/openchamber /usr/local/bin/openchamber
# node:22-slim already owns uid/gid 1000 as "node", matching the host user so bind-mounted
# workspace files keep their owner. Never create another uid-1000 user.
# docker creates missing bind-mount parents as root; pre-create state/config dirs for the app user.
RUN mkdir -p /home/node/.local/state /home/node/.local/share/opencode /home/node/.config/opencode \
 && chown -R node:node /home/node
COPY --chown=node:node entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 755 /usr/local/bin/entrypoint.sh
USER node
ENV NODE_PATH=/opt/oc/node_modules \
    HOME=/home/node \
    OPENCHAMBER_HOST=0.0.0.0 \
    OPENCHAMBER_DATA_DIR=/data \
    OPENCODE_HOST=127.0.0.1 \
    OPENCODE_PORT=4096 \
    OPENCODE_SKIP_START=true \
    OPENCODE_SERVER_USERNAME=opencode
EXPOSE 3002
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=3 \
  CMD curl -fsS http://127.0.0.1:3002/ > /dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

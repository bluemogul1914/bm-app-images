# OpenCode (headless server) + OpenChamber (web UI) in one container.
# They are coupled over localhost HTTP, so a single app avoids cross-container DNS guesswork.
FROM node:22-slim
USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git ripgrep procps && rm -rf /var/lib/apt/lists/*
# node:22-slim already ships uid/gid 1000 as "node" — matching the host user, so bind-mounted
# workspace files keep their owner. Do not create another uid 1000 user.
RUN npm install -g @opencode/cli@2.0.22 @openchamber/web@2.1.0
COPY --chown=node:node entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 755 /usr/local/bin/entrypoint.sh
# docker creates missing bind-mount parents as root; pre-create the state/config dirs so the
# unprivileged user can write to them
RUN mkdir -p /home/node/.local/state /home/node/.local/share/opencode /home/node/.config/opencode \
 && chown -R node:node /home/node
USER node
ENV HOME=/home/node \
    OPENCHAMBER_HOST=0.0.0.0 \
    OPENCHAMBER_DATA_DIR=/data \
    OPENCODE_HOST=127.0.0.1 \
    OPENCODE_PORT=4096 \
    OPENCODE_SKIP_START=true \
    OPENCODE_SERVER_USERNAME=opencode
EXPOSE 3002
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl -fsS http://127.0.0.1:3002/ > /dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

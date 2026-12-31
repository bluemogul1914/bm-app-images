# OpenCode (headless server) + OpenChamber (web UI) in one container.
# They are coupled over localhost HTTP, so a single app avoids cross-container DNS guesswork.
FROM node:22-slim
USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git ripgrep procps && rm -rf /var/lib/apt/lists/*
# uid/gid 1000 matches the host user, so bind-mounted workspace files keep their owner
RUN groupadd -g 1000 app && useradd -m -u 1000 -g 1000 -s /bin/bash app
RUN npm install -g @opencode/cli@2.0.22 @openchamber/web@2.1.0
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 755 /usr/local/bin/entrypoint.sh
USER app
ENV HOME=/home/app \
    OPENCHAMBER_HOST=0.0.0.0 \
    OPENCHAMBER_DATA_DIR=/data \
    OPENCODE_HOST=127.0.0.1 \
    OPENCODE_PORT=4096 \
    OPENCODE_SKIP_START=true \
    OPENCODE_SERVER_USERNAME=opencode
EXPOSE 3002
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

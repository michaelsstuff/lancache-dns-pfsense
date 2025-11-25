FROM debian:stable-slim

# Install required tools: git, unbound, ssh, jq
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git \
        unbound \
        openssh-client \
        ca-certificates \
        bash \
        cron \
        jq && \
    rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR /opt/lancache-sync

# Copy automation script
COPY sync.sh /usr/local/bin/sync-lancache.sh
RUN chmod +x /usr/local/bin/sync-lancache.sh

# Default command: run cron in foreground
CMD ["cron", "-f"]
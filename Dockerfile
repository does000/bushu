FROM alpine AS builder

ARG SING_BOX_VERSION=1.14.0-rc.1

RUN wget https://github.com/SagerNet/sing-box/releases/download/v${SING_BOX_VERSION}/sing-box-${SING_BOX_VERSION}-linux-amd64.tar.gz && \
    tar -xf sing-box-${SING_BOX_VERSION}-linux-amd64.tar.gz && \
    mv sing-box-${SING_BOX_VERSION}-linux-amd64/sing-box /app && \
    wget -O /komari-agent https://github.com/komari-monitor/komari-agent/releases/latest/download/komari-agent-linux-amd64 && \
    chmod +x /komari-agent

############################################################

FROM debian:trixie-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY templates/config.json /config.json
COPY --from=builder /app /app
COPY --from=builder /komari-agent /komari-agent

EXPOSE 8080

CMD ["/bin/sh", "-c", "if [ -n \"$AGENT_ENDPOINT\" ] && [ -n \"$AGENT_TOKEN\" ]; then /komari-agent --disable-auto-update --disable-web-ssh & fi; exec /app run -c /config.json"]

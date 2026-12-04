# Crane Cloud Uganda node — VLESS+WS (Xray)
# UUID is NOT baked into this image. It is read from the $UUID
# environment variable at container start by entrypoint.sh.
FROM alpine:latest

ARG XRAY_VERSION=v26.11.9
# v26.11.9 = latest stable on XTLS/Xray-core GitHub Releases,
# confirmed 2026-12-04 via https://github.com/XTLS/Xray-core/releases/latest
# (released 2026-11-09). Bump the ARG to upgrade; do not hard-code
# the version anywhere else.

RUN apk add --no-cache curl ca-certificates unzip \
    && mkdir -p /etc/xray /tmp/xray-dl \
    && curl -fsSL -o /tmp/xray-dl/xray.zip \
        "https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip" \
    && unzip -o /tmp/xray-dl/xray.zip -d /tmp/xray-dl \
    && mv /tmp/xray-dl/xray /usr/local/bin/xray \
    && chmod +x /usr/local/bin/xray \
    && rm -rf /tmp/xray-dl \
    && apk del unzip

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]

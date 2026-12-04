#!/bin/sh
# Generates /etc/xray/config.json from environment variables at start.
# Required: UUID
# Optional: PORT (default 8080), WS_PATH (default /tk-rail)
set -eu

if [ -z "${UUID:-}" ]; then
  echo "ERROR: UUID environment variable is required but not set." >&2
  echo "Set UUID in the Crane Cloud dashboard (e.g. UUID=<your-uuid>)." >&2
  exit 1
fi

PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/tk-rail}"

mkdir -p /etc/xray

cat > /etc/xray/config.json <<EOF
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${UUID}",
            "level": 0
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "security": "none",
        "wsSettings": {
          "path": "${WS_PATH}"
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "settings": {}
    }
  ]
}
EOF

echo "Generated /etc/xray/config.json (port=${PORT}, ws path=${WS_PATH})"

# Validate before starting; xray -test exits non-zero on bad config.
xray -test -config /etc/xray/config.json

exec xray run -config /etc/xray/config.json

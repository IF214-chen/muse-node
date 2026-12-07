#!/bin/sh
set -eu
: "${UUID:?UUID env var is required}"
WS_PATH="${WS_PATH:-/ray}"
PORT="${PORT:-10000}"
XRAY_PORT="${XRAY_PORT:-10001}"

mkdir -p /etc/xray /tmp/nginx-client-body /tmp/nginx-proxy
cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [{
    "port": ${XRAY_PORT},
    "listen": "127.0.0.1",
    "protocol": "vless",
    "settings": { "clients": [ { "id": "${UUID}" } ], "decryption": "none" },
    "streamSettings": { "network": "ws", "wsSettings": { "path": "${WS_PATH}" } }
  }],
  "outbounds": [ { "protocol": "freedom", "settings": {} } ]
}
EOF

sed -e "s|__PORT__|${PORT}|g" -e "s|__WS_PATH__|${WS_PATH}|g" \
  /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf
nginx -t

/usr/local/bin/xray run -c /etc/xray/config.json &
sleep 1
exec nginx -g 'daemon off;'

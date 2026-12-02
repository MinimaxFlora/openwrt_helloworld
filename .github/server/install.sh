#!/usr/bin/env bash
# One-shot initialisation of the OpenWrt feed server (Debian 12/13 + Caddy).
#
#   bash install.sh
#
# Run as root from a copy of this directory, e.g.
#   scp -r .github/server .github/tools root@<host>:/root/opkg-server-setup
#   ssh root@<host> 'bash /root/opkg-server-setup/install.sh'
#
# What it does:
#   1. generates the usign (opkg) and EC P-256 (apk) signing keypairs, once
#   2. publishes only the public keys into /var/www/opkg
#   3. installs /opt/sbin/opkg-sign, /opt/sbin/apk-sign and /opt/tools/*
#   4. installs the Caddyfile for opkg.tatalvpai.vip and reloads Caddy
#
# It is idempotent: existing keys are never regenerated, so clients keep working.
set -euo pipefail

SELF="${BASH_SOURCE[0]:-}"
if [ -n "$SELF" ] && [ -f "$SELF" ]; then
  HERE="$(cd "$(dirname "$SELF")" && pwd)"
else
  HERE="$(pwd)"
fi
ROOT=/var/www/opkg
KEYS=/opt/opkg-keys
TOOLS=/opt/tools
DOMAIN=opkg.tatalvpai.vip
CADDYFILE_SRC="${HERE}/Caddyfile"

echo "=== 0. preconditions ==="
command -v caddy >/dev/null || { echo "caddy is not installed" >&2; exit 1; }
command -v openssl >/dev/null || { echo "openssl is not installed" >&2; exit 1; }
if [ "$(id -u)" -ne 0 ]; then
  echo "run as root" >&2
  exit 1
fi

echo "=== 1. tools ==="
install -d -m 755 "$TOOLS"
for t in apk usign mkhash ipkg-make-index.sh; do
  src=""
  for c in "${HERE}/tools/$t" "${HERE}/../tools/$t"; do
    [ -f "$c" ] && src="$c" && break
  done
  if [ -n "$src" ]; then
    install -m 755 -o root -g root "$src" "$TOOLS/$t"
  elif [ ! -x "$TOOLS/$t" ]; then
    echo "missing tool $t (expected in ${HERE}/tools or ${HERE}/../tools)" >&2
    exit 1
  fi
done
"$TOOLS/apk" --version

echo "=== 2. signing keys ==="
install -d -m 700 -o root -g root "$KEYS"
if [ ! -s "$KEYS/opkg-signing-key.sec" ]; then
  echo "generating usign keypair"
  "$TOOLS/usign" -G -s "$KEYS/opkg-signing-key.sec" -p "$KEYS/opkg-signing-key.pub" \
    -c "OpenWrt HelloWorld opkg signing key"
else
  echo "keeping existing usign keypair"
fi
if [ ! -s "$KEYS/apk-signing-key.pem" ]; then
  echo "generating apk EC keypair"
  openssl ecparam -name prime256v1 -genkey -noout -out "$KEYS/apk-signing-key.pem" 2>/dev/null
fi
openssl ec -in "$KEYS/apk-signing-key.pem" -pubout -out "$KEYS/apk-signing-key.pub" 2>/dev/null
chmod 600 "$KEYS/opkg-signing-key.sec" "$KEYS/apk-signing-key.pem"
chmod 644 "$KEYS/opkg-signing-key.pub" "$KEYS/apk-signing-key.pub"

echo "=== 3. publish public keys ==="
install -d -m 755 -o caddy -g caddy "$ROOT"
install -m 644 -o root -g root "$KEYS/opkg-signing-key.pub" "$ROOT/key-build.pub"
install -m 644 -o root -g root "$KEYS/apk-signing-key.pub" "$ROOT/key-build.pem"
install -m 644 -o root -g root "${HERE}/index.html" "$ROOT/index.html"

echo "=== 4. signing scripts ==="
install -d -m 755 /opt/sbin
install -m 755 -o root -g root "${HERE}/opkg-sign" /opt/sbin/opkg-sign
install -m 755 -o root -g root "${HERE}/apk-sign" /opt/sbin/apk-sign

echo "=== 5. feed directories ==="
install -d -m 755 -o caddy -g caddy "$ROOT/openwrt-24.10" "$ROOT/openwrt-25.12"

echo "=== 6. caddy ==="
install -d -m 755 -o caddy -g caddy /var/log/caddy
touch /var/log/caddy/opkg-access.log
chown caddy:caddy /var/log/caddy/opkg-access.log
chmod 644 /var/log/caddy/opkg-access.log
caddy fmt --overwrite "$CADDYFILE_SRC" >/dev/null
if ! caddy validate --config "$CADDYFILE_SRC" --adapter caddyfile >/dev/null 2>&1; then
  echo "Caddyfile is invalid, not touching the running config" >&2
  exit 1
fi
bak="/etc/caddy/Caddyfile.bak.$(date +%Y%m%d%H%M%S)"
[ -f /etc/caddy/Caddyfile ] && cp -a /etc/caddy/Caddyfile "$bak"
install -m 644 -o root -g root "$CADDYFILE_SRC" /etc/caddy/Caddyfile
if ! systemctl reload caddy; then
  echo "caddy reload failed, rolling back" >&2
  [ -f "$bak" ] && install -m 644 -o root -g root "$bak" /etc/caddy/Caddyfile && systemctl reload caddy
  exit 1
fi
sleep 2
systemctl is-active caddy

echo "=== 7. summary ==="
ls -l "$ROOT"
echo "usign public key: $(head -1 "$ROOT/key-build.pub")"
echo "apk public key:   $(sed -n '2p' "$ROOT/key-build.pem" | cut -c1-40)..."
echo "https://${DOMAIN}/ is served from ${ROOT}"

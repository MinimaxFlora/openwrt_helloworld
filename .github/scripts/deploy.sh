#!/usr/bin/env bash
# Deploy built packages to the OpenWrt feed server and refresh its metadata.
#
#   deploy.sh upload          copy bin/packages/<arch>/packages_ci/* to the server
#   deploy.sh sign opkg|apk   rebuild + sign the repository index on the server
#
# Environment:
#   VPS_HOST, VPS_PORT, VPS_USER   server address (defaults: port 22, user root)
#   VPS_SSH_KEY | VPS_PASSWORD     authentication (key preferred)
#   TAG, ARCH                      matrix values, e.g. openwrt-24.10 / x86_64
#   SRC                            local directory to upload (upload only)
set -euo pipefail

: "${VPS_HOST:?VPS_HOST is required}"
: "${TAG:?TAG is required}"
: "${ARCH:?ARCH is required}"
VPS_PORT="${VPS_PORT:-22}"
VPS_USER="${VPS_USER:-root}"
REMOTE_DIR="/var/www/opkg/${TAG}/${ARCH}"
MODE="${1:-upload}"

SSH_OPTS=(
  -o StrictHostKeyChecking=no
  -o UserKnownHostsFile=/dev/null
  -o LogLevel=ERROR
  -o ConnectTimeout=20
  -o ServerAliveInterval=15
  -p "${VPS_PORT}"
)

if [[ -n "${VPS_SSH_KEY:-}" ]]; then
  install -m 700 -d "${HOME}/.ssh"
  printf '%s\n' "${VPS_SSH_KEY}" > "${HOME}/.ssh/opkg_deploy"
  chmod 600 "${HOME}/.ssh/opkg_deploy"
  SSH=(ssh -i "${HOME}/.ssh/opkg_deploy" "${SSH_OPTS[@]}" "${VPS_USER}@${VPS_HOST}")
elif [[ -n "${VPS_PASSWORD:-}" ]]; then
  if ! command -v sshpass >/dev/null 2>&1; then
    SUDO=""
    command -v sudo >/dev/null 2>&1 && SUDO="sudo"
    ${SUDO} apt-get update -qq
    ${SUDO} apt-get install -y -qq sshpass
  fi
  SSH=(sshpass -p "${VPS_PASSWORD}" ssh "${SSH_OPTS[@]}" "${VPS_USER}@${VPS_HOST}")
else
  echo "::error::either VPS_SSH_KEY or VPS_PASSWORD must be set"
  exit 1
fi

case "${MODE}" in
  upload)
    : "${SRC:?SRC is required for upload}"
    if [[ ! -d "${SRC}" ]]; then
      echo "::error::no such directory: ${SRC}"
      exit 1
    fi
    count=$(find "${SRC}" -maxdepth 1 -type f | wc -l)
    echo "==> uploading ${count} files to ${VPS_USER}@${VPS_HOST}:${REMOTE_DIR}"
    # clean slate, exactly like the FTP deployment it replaces
    "${SSH[@]}" "mkdir -p '${REMOTE_DIR}' && find '${REMOTE_DIR}' -mindepth 1 -delete" < /dev/null
    tar -C "${SRC}" -czf - . | "${SSH[@]}" "tar -xzf - -C '${REMOTE_DIR}'"
    "${SSH[@]}" "chmod -R a+rX '${REMOTE_DIR}'" < /dev/null
    echo "==> upload finished"
    ;;
  sign)
    case "${2:-}" in
      opkg) TOOL=/opt/sbin/opkg-sign ;;
      apk)  TOOL=/opt/sbin/apk-sign ;;
      *)    echo "::error::usage: deploy.sh sign opkg|apk"; exit 1 ;;
    esac
    echo "==> ${TOOL} ${TAG} ${ARCH}"
    "${SSH[@]}" "${TOOL} '${TAG}' '${ARCH}'" < /dev/null
    echo "==> index rebuilt and signed"
    ;;
  *)
    echo "::error::unknown mode: ${MODE}"
    exit 1
    ;;
esac

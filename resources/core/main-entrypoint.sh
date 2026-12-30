#!/bin/bash
set -e

umask 0002

ASSETS_PATH="/home/frappe/frappe-bench/sites/assets"
BAKED_PATH="/home/frappe/frappe-bench/assets"

echo "Linking fresh assets to volume..."
mkdir -p "$(dirname "$ASSETS_PATH")"
if [[ -d $ASSETS_PATH && ! -L $ASSETS_PATH ]]; then
  rm -rf "$ASSETS_PATH"
fi
# Containers sharing the sites volume can start at the same time, so replace the link atomically.
LINK_DIR=$(mktemp -d "$(dirname "$ASSETS_PATH")/.assets.XXXXXX")
ln -s "$BAKED_PATH" "$LINK_DIR/assets"
mv -fT "$LINK_DIR/assets" "$ASSETS_PATH"
rmdir "$LINK_DIR"

if [[ ${1##*/} == node && ${2:-} -ef apps/frappe/socketio.js ]]; then
  "$1" /usr/local/lib/check-backend.js --realtime
fi

exec "$@"

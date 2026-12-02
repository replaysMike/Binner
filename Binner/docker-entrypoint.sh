#!/bin/bash
# Binner container entrypoint
# - Started as root (default): restores the default configuration if /config is an empty
#   bind mount, gives the data folders to PUID:PGID, then runs Binner as that user.
# - Started with --user: does the configuration step only, then runs Binner as that user.
set -euo pipefail

PUID=${PUID:-1001}
PGID=${PGID:-1001}

case "$PUID$PGID" in
  *[!0-9]*) echo "[entrypoint] ERROR: PUID and PGID must be numbers (PUID=$PUID PGID=$PGID)"; exit 1 ;;
esac

# An empty folder mounted on /config hides the files of the image: copy the defaults
for f in appsettings.json nlog.config; do
  if [ ! -s "/config/$f" ]; then
    echo "[entrypoint] /config/$f is missing, copying the default one"
    cp "/defaults/$f" "/config/$f"
  fi
done

if [ "$(id -u)" != 0 ]; then
  exec "$@"
fi

# Host folders are often created by Docker as root: give them to the user Binner runs as.
# Only the entries that are not theirs yet, so restarts stay fast.
for d in /config /data /userfiles /certificates /app/logs; do
  find "$d" \( ! -user "$PUID" -o ! -group "$PGID" \) -exec chown -h "$PUID:$PGID" {} + \
    || echo "[entrypoint] WARNING: could not change the owner of every file in $d"
done

export HOME=/tmp
exec setpriv --reuid="$PUID" --regid="$PGID" --clear-groups -- "$@"

#!/bin/sh
# Runs after the deb or rpm package is removed or upgraded.
#   deb: $1 = remove | purge | upgrade | ...
#   rpm: $1 = versions left afterwards (0 = removal, 1 = upgrade)
# The service user is kept, so its ID is never reused for files left behind.
set -e

NAME=mailstatus-collector

# Only "apt purge" deletes the journal position and the logs.
if [ "$1" = purge ]; then
	rm -rf "/var/lib/$NAME" "/var/log/$NAME"
fi

if [ -d /run/systemd/system ]; then
	systemctl daemon-reload || true
fi

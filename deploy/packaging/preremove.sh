#!/bin/sh
# Runs before the deb or rpm package is removed or upgraded.
#   deb: $1 = remove | upgrade | deconfigure
#   rpm: $1 = versions left afterwards (0 = removal, 1 = upgrade)
set -e

case "$1" in
remove | 0)
	if [ -d /run/systemd/system ]; then
		systemctl disable --now mailstatus-collector.service || true
	fi
	;;
esac

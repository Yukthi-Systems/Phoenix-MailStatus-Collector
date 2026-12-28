#!/bin/sh
# Runs after the deb or rpm package is installed or upgraded.
#   deb: $1 = configure, $2 = previous version (empty on a first install)
#   rpm: $1 = number of installed versions (1 = first install, 2 = upgrade)
set -e

NAME=mailstatus-collector

if ! getent passwd "$NAME" >/dev/null; then
	nologin=/usr/sbin/nologin
	[ -x "$nologin" ] || nologin=/sbin/nologin
	useradd --system --user-group --no-create-home --home-dir /nonexistent \
		--shell "$nologin" "$NAME"
fi

# A unit from install.sh in /etc takes precedence over the packaged one.
if [ -e "/etc/systemd/system/$NAME.service" ]; then
	echo "WARNING: /etc/systemd/system/$NAME.service (from install.sh) overrides the" >&2
	echo "         packaged unit; see \"Moving from install.sh\" in INSTALL.md." >&2
fi

# No systemd running, e.g. in a container or an image build.
[ -d /run/systemd/system ] || exit 0

systemctl daemon-reload
case "$1:$2" in
configure: | 1:*)
	echo "$NAME is installed but not started. Edit /etc/$NAME/env, then run:"
	echo "  systemctl enable --now $NAME"
	;;
*)
	# Upgrade: restart only if it is running.
	systemctl try-restart "$NAME.service" || true
	;;
esac

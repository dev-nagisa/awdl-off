#!/bin/sh
# Remove awdl-off and restore the awdl0 interface (needs root).
set -e
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"

LABEL=io.github.dev-nagisa.awdl-off

launchctl bootout "system/$LABEL" 2>/dev/null || true
rm -f "/Library/LaunchDaemons/$LABEL.plist" /usr/local/sbin/awdl-off /var/log/awdl-off.log
/sbin/ifconfig awdl0 up 2>/dev/null || true
echo "uninstalled; awdl0:"
/sbin/ifconfig awdl0 | /usr/bin/head -1

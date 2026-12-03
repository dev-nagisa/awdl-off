#!/bin/sh
# Install awdl-off as a boot-time launchd daemon (needs root).
set -e
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"

HERE=$(cd "$(dirname "$0")" && pwd)
LABEL=io.github.dev-nagisa.awdl-off

mkdir -p /usr/local/sbin /var/log
install -o root -g wheel -m 755 "$HERE/scripts/awdl-off" /usr/local/sbin/awdl-off
install -o root -g wheel -m 644 "$HERE/launchd/$LABEL.plist" "/Library/LaunchDaemons/$LABEL.plist"

# Reload so an existing installation is replaced cleanly
launchctl bootout "system/$LABEL" 2>/dev/null || true
launchctl bootstrap system "/Library/LaunchDaemons/$LABEL.plist"
launchctl kickstart -k "system/$LABEL"

echo "installed:"
launchctl print "system/$LABEL" | /usr/bin/grep -E 'state|path' | /usr/bin/head -2
/sbin/ifconfig awdl0 | /usr/bin/head -1

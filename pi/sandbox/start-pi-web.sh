#!/bin/sh
set -e

# Link bundled theme-only PI WEB plugins into the live data dir (idempotent).
plugin_dir="${PI_WEB_DATA_DIR:-$HOME/.pi-web}/plugins"
mkdir -p "$plugin_dir"
[ -e "$plugin_dir/catppuccin" ] || ln -s /opt/pi-web-plugins/catppuccin "$plugin_dir/catppuccin"

pi-web-sessiond &
exec pi-web-server

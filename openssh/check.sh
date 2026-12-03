#!/usr/bin/env bash
# Prints Debian testing's openssh version when apt.0x23.me/openssh doesn't have it yet.
set -euo pipefail

upstream=$(curl -fsS 'https://qa.debian.org/madison.php?package=openssh&table=debian&s=forky&a=source&text=on' |
  awk -F'|' '{ gsub(/ /, "", $2); print $2; exit }')
[ -n "$upstream" ] || { echo "openssh not found in Debian testing" >&2; exit 1; }

published=$(curl -fsS https://apt.0x23.me/openssh/dists/trixie/main/binary-amd64/Packages 2>/dev/null |
  awk '/^Package: openssh-server$/ { f = 1 } f && /^Version:/ { print $2; exit }' || true)

[ "$published" = "${upstream}~bpo13+0s0y1" ] || echo "$upstream"

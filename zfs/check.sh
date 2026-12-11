#!/usr/bin/env bash
# Prints the zfs-dkms version build.sh makes when apt.0x23.me/zfs doesn't have it yet.
# The version is fixed: Proxmox's 2.4.4-pve1 with our patches (see build.sh).
set -euo pipefail

version=2.4.4-pve1+0s0y1

published=$(curl -fsS https://apt.0x23.me/zfs/dists/trixie/main/binary-amd64/Packages 2>/dev/null |
  awk '/^Package: zfs-dkms$/ { f = 1 } f && /^Version:/ { print $2; exit }' || true)

[ "$published" = "$version" ] || echo "$version"

#!/usr/bin/env bash
# publish-apt.sh <debdir> <outdir>: signed APT repo (trixie, main) of the .deb files in <debdir>,
# written to <outdir>. Signs with the first secret key in gpg.
set -euo pipefail
debdir=$(realpath "$1") out=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cat > "$work/aptly.conf" <<CONF
{ "rootDir": "$work/aptly", "architectures": ["amd64"], "gpgProvider": "gpg" }
CONF
aptly() { command aptly -config="$work/aptly.conf" "$@"; }

key=$(gpg --list-secret-keys --with-colons | awk -F: '/^fpr/ { print $10; exit }')
aptly repo create -distribution=trixie -component=main repo >/dev/null
aptly repo add repo "$debdir" >/dev/null
aptly publish repo -batch -gpg-key="$key" -origin=apt.0x23.me repo >/dev/null

rm -rf "$out" && mkdir -p "$out"
cp -r "$work/aptly/public/dists" "$work/aptly/public/pool" "$out/"
gpg --armor --export "$key" > "$out/KEY.gpg"

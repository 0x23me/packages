#!/usr/bin/env bash
# Rebuilds Debian testing's openssh <version> for trixie. Runs as root in debian:trixie.
set -euo pipefail
version=$1
export DEBIAN_FRONTEND=noninteractive

# apt checks the source against Debian's signed index
cat > /etc/apt/sources.list.d/forky-src.sources <<SRC
Types: deb-src
URIs: http://deb.debian.org/debian
Suites: forky
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
SRC
apt-get update -qq
apt-get install -y -qq --no-install-recommends build-essential devscripts equivs >/dev/null

mkdir -p /build && cd /build
apt-get source -qq "openssh=$version"
cd openssh-*/
mk-build-deps -i -r -t 'apt-get -y -qq --no-install-recommends' debian/control >/dev/null
DEBFULLNAME=0x23 DEBEMAIL=packages@0x23.me dch -b -v "${version}~bpo13+0s0y1" -D trixie --force-distribution \
  "Rebuild of Debian testing's $version for trixie."
DEB_BUILD_PROFILES="noudeb pkg.openssh.nognome" dpkg-buildpackage -us -uc -b

cd /build
cp openssh-client_*.deb openssh-common_*.deb openssh-server_*.deb openssh-sftp-server_*.deb ssh_*.deb /out/

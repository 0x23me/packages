#!/usr/bin/env bash
# Builds zfs-dkms <version>: the ZFS kernel modules of Proxmox's zfs-linux 2.4.4-pve1 with our
# patches from patches/, as DKMS source. Runs as root in debian:trixie.
set -euo pipefail
version=$1                # 2.4.4-pve1+0s0y1
upstream=${version%%-*}   # 2.4.4, the DKMS version and the META Version
release=${version#*-}     # pve1+0s0y1, the META Release: the modules report 2.4.4-pve1+0s0y1
export DEBIAN_FRONTEND=noninteractive

# Proxmox's zfsonlinux packaging of zfs-linux 2.4.4-pve1, the ZFS in proxmox-kernel 7.3.7-1 and 7.3.8-1
commit=7970b7192632d00c8543020a59c22d0ae3937bef

apt-get update -qq
apt-get install -y -qq --no-install-recommends build-essential debhelper dh-dkms devscripts git \
  ca-certificates quilt autoconf automake libtool >/dev/null

mkdir -p /build && cd /build
git clone -q https://git.proxmox.com/git/zfsonlinux.git
git -C zfsonlinux checkout -q "$commit"
git -C zfsonlinux submodule update -q --init upstream
grep -q "^zfs-linux ($upstream-pve1)" zfsonlinux/debian/changelog

# The source as Proxmox's kernel build uses it: OpenZFS with Proxmox's patches, then ours
mkdir pkg
cp -a zfsonlinux/upstream pkg/src
rm -rf pkg/src/.git
cp -a zfsonlinux/debian/patches pkg/src/patches
cp /pkg/patches/*.patch pkg/src/patches/
(cd /pkg/patches && ls *.patch) >> pkg/src/patches/series
cd pkg/src
QUILT_PATCHES=patches quilt push -a -q
rm -rf patches .pc
sed -i -e "s/^Version:.*/Version:      $upstream/" -e "s/^Release:.*/Release:      $release/" META
printf '#define\tZFS_META_GITREV "%s"\n' "$version" > include/zfs_gitrev.h
./autogen.sh >/dev/null 2>&1
rm -rf autom4te.cache

# DKMS configuration as OpenZFS generates it, plus --enable-linux-experimental like Proxmox's
# kernel build: 2.4.4 lists Linux 7.2 as its newest kernel
scripts/dkms.mkconf -n zfs -v "$upstream" -f ../zfs-dkms.dkms
sed -i 's/^  --with-config=kernel$/&\n  --enable-linux-experimental/' ../zfs-dkms.dkms
grep -q -- --enable-linux-experimental ../zfs-dkms.dkms

cd /build/pkg
cp -a /pkg/debian/. debian/
mv zfs-dkms.dkms debian/
DEBFULLNAME=0x23 DEBEMAIL=packages@0x23.me dch --create --package zfs-dkms -v "$version" -D trixie \
  "Proxmox's zfs-linux $upstream-pve1 kernel modules with: $(cd /pkg/patches && ls *.patch | tr '\n' ' ')"
DKMS_VERSION=$upstream dpkg-buildpackage -us -uc -b

cp /build/zfs-dkms_*.deb /out/

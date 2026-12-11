# packages

Our own Linux package builds, published to apt.0x23.me.

Each package has a folder with:

- `check.sh` prints a version when a new build is needed, else nothing
- `build.sh <version>` runs in a `debian:trixie` container and leaves the `.deb` files in `/out`

`check.yml` runs every package's check daily and starts `build.yml` for new versions. `build.yml` builds on b-builder and publishes to `https://apt.0x23.me/<package>`. A failed build opens an issue.

## openssh

Debian testing's OpenSSH, rebuilt for Debian 13 (trixie). Debian 13 ships 10.0; the post-quantum key type `ssh-mldsa44-ed25519` needs 10.6.

The version is the Debian one with `~bpo13+0s0y1` added, so any official Debian package of the same version replaces it.

```sh
wget -qO /usr/share/keyrings/apt.0x23.me.asc https://apt.0x23.me/openssh/KEY.gpg
echo "deb [signed-by=/usr/share/keyrings/apt.0x23.me.asc] https://apt.0x23.me/openssh trixie main" > /etc/apt/sources.list.d/openssh.list
apt update && apt install openssh-server openssh-client
```

## zfs

`zfs-dkms`: the ZFS kernel modules of Proxmox's zfs-linux 2.4.4-pve1, the ZFS in the 7.3.7-1 and 7.3.8-1 kernels, with fixes from `zfs/patches/` that OpenZFS has merged but not released. DKMS builds them for every kernel with headers, into `updates/dkms`, where they take the place of the kernel's own `zfs.ko` and `spl.ko`, also in the initramfs.

The only patch is OpenZFS 4733b98c28 (#19515), without its test: a pool whose disk is gone no longer crashes the kernel when its snapshots are listed.

The version is `2.4.4-pve1+0s0y1`, and the modules report the same. The package needs zfsutils-linux 2.4.4, so apt keeps zfsutils at 2.4.4 while it is installed.

- When Proxmox moves ZFS past 2.4.4 without the fix: point `build.sh` at the zfsonlinux commit of the new release, check that the patch still applies, and raise the version and the zfsutils range in `check.sh` and `debian/control`.
- When a Proxmox ZFS release has the fix: remove the package (`apt purge zfs-dkms`, then `update-initramfs -u -k all`) and this folder.

```sh
wget -qO /usr/share/keyrings/apt.0x23.me.asc https://apt.0x23.me/zfs/KEY.gpg
echo "deb [signed-by=/usr/share/keyrings/apt.0x23.me.asc] https://apt.0x23.me/zfs trixie main" > /etc/apt/sources.list.d/zfs.list
apt update && apt install zfs-dkms
```

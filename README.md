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

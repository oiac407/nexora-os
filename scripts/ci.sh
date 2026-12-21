#!/bin/bash
# Only on an ephemeral GitHub-hosted runner, in a private mount namespace.
set -euo pipefail
root=$(mktemp -d)
image=$(docker create debian:trixie-slim)
docker export "$image" | tar -xf - -C "$root"
docker rm "$image"
cp -L /etc/resolv.conf "$root/etc/resolv.conf"
mkdir "$root/src"
mount --bind "$PWD" "$root/src"
mount --rbind /dev "$root/dev"
mount -t proc proc "$root/proc"
mount -t sysfs sysfs "$root/sys"
chroot "$root" bash -ec '
cd /src
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends $(cat build/dependencies)
scripts/build.sh'

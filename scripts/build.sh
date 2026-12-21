#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
src=$PWD
out=$PWD/out
iso=NEXORA-OS-0.1-alpha-amd64.iso
[[ $EUID == 0 && $(uname -m) == x86_64 && $(cat /etc/debian_version) == 13* ]] || { echo "Debian 13 amd64 mit root erforderlich"; exit 1; }
[[ ! -e work && ! -e $out/$iso ]] || { echo "Neues Arbeitsverzeichnis verwenden"; exit 1; }
mkdir -p "$out"
exec > >(tee "$out/build.log") 2>&1
trap 'echo "FAIL line $LINENO" > "$out/build-report.txt"' ERR
uname -srmo
df -h .
free -h
test "$(df -Pk . | awk 'END{print $4}')" -ge 12582912
test "$(awk '/MemTotal/{print $2}' /proc/meminfo)" -ge 3500000
for tool in lb debootstrap xorriso mksquashfs rsvg-convert; do command -v "$tool"; done
chroot / /bin/true
probe=$(mktemp -d)
mount -t tmpfs -o size=1m tmpfs "$probe"
touch "$probe/write"
umount "$probe"
rmdir "$probe"
mkdir work
cd work
"$src/build/configure.sh"
lb build
images=(*.iso)
test "${#images[@]}" = 1
mv "${images[0]}" "$out/$iso"
cd "$out"
xorriso -indev "$iso" -report_el_torito plain > boot.txt
grep -q BIOS boot.txt
grep -q UEFI boot.txt
xorriso -indev "$iso" -ls /live > live.txt
for item in vmlinuz initrd filesystem.squashfs; do grep -q "$item" live.txt; done
xorriso -osirrox on -indev "$iso" -extract /live/filesystem.packages packages.txt
test -s packages.txt
sha256sum "$iso" > SHA256SUMS
sha256sum -c SHA256SUMS
{ echo "NEXORA OS 0.1 Alpha Foundation | trixie amd64 | BIOS + UEFI OK"; date -u; dpkg-query -W live-build debootstrap; } > build-report.txt

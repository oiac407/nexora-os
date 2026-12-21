#!/bin/bash
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
lb config --distribution trixie --architectures amd64 --binary-images iso-hybrid \
 --bootloaders "syslinux grub-efi" --debian-installer none --archive-areas main \
 --apt-recommends false --firmware-binary false --firmware-chroot false \
 --updates true --security true --cache false --iso-volume NEXORA_01 \
 --iso-application "NEXORA OS 0.1 Alpha" --iso-publisher "NEXORA OS" \
 --bootappend-live "boot=live components username=nexora hostname=nexora console=ttyS0,115200 console=tty0"
root=config/includes.chroot
data=$root/usr/share/nexora
mkdir -p "$data" "$root"/{etc/{xdg/autostart,sddm.conf.d,skel/.config,systemd/system/multi-user.target.wants},usr/{bin,share/{applications,pixmaps}}}
cp "$src/build/nexora.list.chroot" config/package-lists/
cp "$src"/branding/*.svg "$src/desktop/layout.js" "$src/README.md" "$data/"
for mode in dark light; do rsvg-convert "$data/$mode.svg" > "$data/$mode.png"; done
cp "$data/nexora.svg" "$root/usr/share/pixmaps/"
install -m755 "$src/apps/nexora-welcome" "$root/usr/bin/"
install -m755 "$src/tests/guest.sh" "$data/"
cp "$src/desktop/nexora.desktop" "$root/usr/share/applications/"
sed 's/^Exec=.*/Exec=nexora-welcome --login/' "$src/desktop/nexora.desktop" > "$root/etc/xdg/autostart/nexora.desktop"
echo -e '[Theme]\nCurrent=breeze' > "$root/etc/sddm.conf.d/nexora.conf"
echo -e '[General]\nColorScheme=BreezeDark\nAccentColor=120,96,255' > "$root/etc/skel/.config/kdeglobals"
cat > "$root/etc/systemd/system/nexora-check.service" <<'UNIT'
[Unit]
ConditionPathExists=/sys/class/dmi/id/product_name
After=basic.target
[Service]
Type=simple
ExecCondition=/usr/bin/grep -qx NexoraTest /sys/class/dmi/id/product_name
ExecStart=/usr/share/nexora/guest.sh
TimeoutStartSec=1200
StandardOutput=tty
TTYPath=/dev/ttyS1
UNIT
ln -sf ../nexora-check.service "$root/etc/systemd/system/multi-user.target.wants/"
install -m755 "$src"/build/*.hook.* config/hooks/live/
install -Dm755 "$src/build/0086-nexora-session" "$root/usr/lib/live/config/0086-nexora-session"

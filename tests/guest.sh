#!/bin/bash
set -eu
echo NEXORA_KERNEL_$(uname -r)
until id nexora >/dev/null 2>&1; do sleep 2; done
uid=$(id -u nexora)
until [[ -f /run/user/$uid/nexora-ready ]] && pgrep -u "$uid" -x plasmashell >/dev/null; do sleep 3; done
echo NEXORA_PLASMA_WINDOW
grep -q 'NEXORA OS' /etc/os-release
test -s /usr/share/nexora/dark.png
for cmd in firefox-esr dolphin konsole kate libreoffice vlc gwenview plasma-discover systemsettings plasma-systemmonitor ark nexora-welcome nmcli; do
    command -v "$cmd"
done
systemctl is-active graphical.target NetworkManager
systemctl --failed --no-legend
test -z "$(systemctl --failed --no-legend)"
echo NEXORA_READY

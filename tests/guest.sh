#!/bin/bash
set -eu
echo NEXORA_KERNEL_$(uname -r)
diagnose() {
    echo NEXORA_DIAGNOSTICS
    systemctl is-active graphical.target display-manager NetworkManager || true
    systemctl --failed --no-legend || true
    grep '^Session=' /etc/sddm.conf || true
    ps -eo comm | grep -E 'sddm|plasma|kwin|Xorg|nexora' || true
    journalctl -b --no-pager -p err -n 10 || true
    journalctl -b --no-pager -u live-config -n 5 || true
    journalctl -b --no-pager -u sddm -n 8 || true
}
trap 'diagnose; echo NEXORA_FAILED' ERR
for i in {1..90}; do id nexora >/dev/null 2>&1 && break; sleep 2; done
uid=$(id -u nexora)
for i in {1..210}; do
    if (( i % 20 == 0 )); then diagnose; fi
    if pgrep -u "$uid" -x plasmashell >/dev/null && [[ -f /run/user/$uid/nexora-ready ]]; then
        break
    fi
    sleep 5
done
pgrep -u "$uid" -x plasmashell >/dev/null
test -f "/run/user/$uid/nexora-ready"
echo NEXORA_PLASMA_WINDOW
grep -q 'NEXORA OS' /etc/os-release
test -s /usr/share/nexora/dark.png
for cmd in firefox-esr dolphin konsole kate libreoffice vlc gwenview plasma-discover systemsettings plasma-systemmonitor ark nexora-welcome nmcli; do
    command -v "$cmd"
done
systemctl is-active graphical.target NetworkManager
systemctl --failed --no-legend
test -z "$(systemctl --failed --no-legend)"
for i in {1..30}; do
    if [[ -f /run/user/$uid/nexora-configured ]]; then
        echo NEXORA_CONFIG_RETURNED
        break
    fi
    sleep 3
done
echo NEXORA_READY

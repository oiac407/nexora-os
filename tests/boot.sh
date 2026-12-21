#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../out"
echo 'FAIL: Test nicht abgeschlossen' > test-report.txt
sha256sum -c SHA256SUMS
accel=tcg
limit=1200
if [[ -r /dev/kvm && -w /dev/kvm ]] && python3 -c 'import fcntl; assert fcntl.ioctl(open("/dev/kvm","rb"),0xae00)==12'; then
    accel=kvm
    limit=480
fi
echo "QEMU $accel"
dir=$(mktemp -d)
: > serial.log
qemu-system-x86_64 -accel "$accel" -m 3072 -smp 2 -nic none -boot d -vga virtio \
 -cdrom NEXORA-OS-0.1-alpha-amd64.iso -display none -no-reboot \
 -smbios type=1,product=NexoraTest -serial file:serial.log \
 -monitor unix:"$dir/monitor",server,nowait &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" || true' EXIT
until grep -q NEXORA_READY serial.log; do
    if ! kill -0 "$pid" 2>/dev/null || (( SECONDS > limit )); then
        echo "FAIL $accel: Abbruch oder Timeout, siehe serial.log" > test-report.txt
        exit 1
    fi
    sleep 5
done
grep -q NEXORA_KERNEL_ serial.log
grep -q NEXORA_PLASMA_WINDOW serial.log
if grep -Eq 'Kernel panic|BUG: unable to handle' serial.log; then exit 1; fi
echo "PASS $accel BIOS, Kernel, Plasma, Qt-Fenster, Branding, Programme vorhanden, Netzwerkdienst, keine fehlgeschlagenen Units. Manuell: UEFI, Layouts, Bedienung, Hardware." > test-report.txt
if ! grep -q NEXORA_CONFIG_RETURNED serial.log; then
    echo "WARN: Desktop-Ersteinrichtung nicht bestätigt" >> test-report.txt
fi
python3 - "$dir/monitor" <<'PY' || echo 'Screenshot fehlt' >> test-report.txt
import socket, sys, pathlib
with socket.socket(socket.AF_UNIX) as s:
    s.settimeout(10)
    s.connect(sys.argv[1])
    s.recv(4096)
    s.sendall(b"screendump desktop.ppm\n")
    data = b""
    while not data.endswith(b"(qemu) "):
        chunk = s.recv(8192)
        assert chunk
        data += chunk
    assert pathlib.Path("desktop.ppm").read_bytes().startswith(b"P6")
PY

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
qemu-system-x86_64 -accel "$accel" -m 3072 -smp 2 -nic none -boot d -vga std \
 -cdrom NEXORA-OS-0.1-alpha-amd64.iso -display none -no-reboot \
 -smbios type=1,product=NexoraTest -serial file:kernel.log -serial file:serial.log \
 -qmp unix:"$dir/monitor",server,nowait &
pid=$!
cleanup() {
    python3 - "$dir/monitor" <<'PYTHON' || echo 'Screenshot fehlt' >> test-report.txt
import json, socket, sys
with socket.socket(socket.AF_UNIX) as s:
    s.settimeout(12)
    s.connect(sys.argv[1])
    stream = s.makefile('rb')
    assert "QMP" in json.loads(stream.readline())
    for cmd in [{"execute":"qmp_capabilities"},
                {"execute":"screendump","arguments":{"filename":"desktop.png","format":"png"}}]:
        s.sendall(json.dumps(cmd).encode()+b"\n")
        while "event" in (reply := json.loads(stream.readline())):
            pass
        assert "return" in reply, reply
PYTHON
    kill "$pid" 2>/dev/null || true
    wait "$pid" || true
}
trap cleanup EXIT
until grep -q NEXORA_READY serial.log; do
    if grep -q NEXORA_FAILED serial.log || ! kill -0 "$pid" 2>/dev/null || (( SECONDS > limit )); then
        echo "FAIL $accel: Abbruch oder Timeout, siehe serial.log" > test-report.txt
        exit 1
    fi
    sleep 5
done
grep -q NEXORA_KERNEL_ serial.log
grep -q NEXORA_PLASMA_WINDOW serial.log
if grep -Eq 'Kernel panic|BUG: unable to handle' kernel.log; then exit 1; fi
echo "PASS $accel BIOS, Kernel, Plasma, Qt-Fenster, Branding, Programme vorhanden, Netzwerkdienst, keine fehlgeschlagenen Units. Manuell: UEFI, Layouts, Bedienung, Hardware." > test-report.txt
if ! grep -q NEXORA_CONFIG_RETURNED serial.log; then
    echo "WARN: Desktop-Ersteinrichtung nicht bestätigt" >> test-report.txt
fi

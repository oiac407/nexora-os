#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
for file in build/0086-nexora-session build/*.sh build/*.hook.* scripts/*.sh tests/*.sh; do bash -n "$file"; done
python3 - <<'PY'
from pathlib import Path
import xml.etree.ElementTree as ET
compile(Path('apps/nexora-welcome').read_text(), 'welcome', 'exec')
for svg in Path('branding').glob('*.svg'):
    ET.parse(svg)
packages = Path('build/nexora.list.chroot').read_text().split()
assert len(set(packages)) == len(packages)
assert {'linux-image-amd64','live-boot','plasma-desktop','sddm','python3-pyqt6'} <= set(packages)
PY
if command -v node >/dev/null; then node tests/layout.cjs; fi
echo 'Konfiguration OK'

# Prüfbericht · 0.1 Alpha

**Bestanden** in der Cloud und einem temporären rootless Debian-13-Container

- Bash-Syntax, Python-Kompilierung, SVG-XML und Workflow-YAML geparst.
- APT-Simulation der Pakete für Build und Live-System ohne Empfehlungen.
- live-build 20250505+deb13u1 erzeugte mit lb config die amd64-Konfiguration
  mit syslinux und grub-efi. PNG-Rendering und Ablage der Hooks geprüft.
- Menü-Hook mit Debian-Vorlagen für BIOS und Testeintrag für GRUB geprüft.
- Qt-Offscreen-Test für Logo, Fenster, RAM-Text und acht Schaltflächen.
- Node-Test aller Layouts mit simulierten Panels inklusive Widget-Fehler.

## Erster GitHub-Build

[Actions-Lauf 50852498348](https://github.com/oiac407/nexora-os/actions/runs/50852498348)
mit Commit f2f4b4e. Gesamtstatus fehlgeschlagen.

- Erfolgreich gebaut auf dem öffentlichen Standardrunner ubuntu-24.04.
  Das ISO enthielt 591592 Sektoren. xorriso fand BIOS und UEFI,
  Kernel, initrd, SquashFS und Paketmanifest. SHA-256 zweimal bestätigt.
- QEMU (TCG, BIOS) startete den Kernel 6.12.122+deb13-amd64 und erreichte
  die serielle Anmeldung von Debian 13 auf nexora. Der Gastprüfdienst startete.
- Timeout nach 20 Minuten ohne kombiniertes Plasma-/Fenstersignal.
  Die Ursache ist offen. Der alte Test wartete zugleich auf die Ersteinrichtung.
  SDDM, Plasma, Welcome, Branding, Netzwerk und Programmverfügbarkeit im Gast
  sind unbestätigt. Kein Screenshot. Kein UEFI-Starttest.
- Upload deaktiviert, keine Artefakte. Die ISO existierte nur auf dem Runner.
  SHA-256 nur für dieses verworfene Image, nicht für spätere Builds

      730fc7dbf80c5c76fb35acf9dc4f7b4ffe6e573b64aebedc6ccc38e6b32ff58c  NEXORA-OS-0.1-alpha-amd64.iso

## Änderungen nach dem ersten Lauf

Plasma X11 für die Live-Anmeldung, virtio-Grafik in QEMU, zusätzliche serielle
Diagnosen sowie getrennte Meldungen für Fenster und Ersteinrichtung.
Umstellung der SDDM-Konfiguration an einem Testbeispiel, erneutes lb config
und Qt-Offscreen-Start ohne Plasma erfolgreich geprüft. Kein zweiter ISO-Build.
Die Meldung NEXORA_CONFIG_RETURNED bestätigt nur die Rückkehr der Befehle.
Layout, Apps, Farben, Ton, Netzwerk und Hardware manuell kontrollieren.

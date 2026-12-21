# Prüfbericht · 0.1 Alpha

**Bestanden** in der Cloud und einem temporären rootless Debian-13-Container

- Bash-Syntax, Python-Kompilierung, SVG-XML und Workflow-YAML geparst.
- APT-Simulation der Pakete für Build und Live-System ohne Empfehlungen.
- live-build 20250505+deb13u1 erzeugte mit lb config die amd64-Konfiguration
  mit syslinux und grub-efi. PNG-Rendering und Ablage der Hooks geprüft.
- Menü-Hook mit Debian-Vorlagen für BIOS und Testeintrag für GRUB geprüft.
- Qt-Offscreen-Test für Logo, Fenster, RAM-Text und acht Schaltflächen.
- Node-Test aller Layouts mit simulierten Panels inklusive Widget-Fehler.

**Fehlgeschlagene Voraussetzung** Der tmpfs-Mount im rootless Container
wurde abgewiesen. Die Shell hat keine Linux-Capabilities. Kein Ausweichen
auf privilegierte Container. Kein KVM-Gerät.

**Nicht ausgeführt** Vollbuild, ISO-Strukturprüfung, ISO-Prüfsumme, QEMU,
Desktop-Screenshot und GitHub Actions. Kein verifiziertes kostenloses
Speicherkontingent für ein großes ISO-Artefakt. Kein Bootnachweis.

**Manuell offen** BIOS und UEFI, Bootmenü, Anmeldung, Panelwechsel und
Wiederherstellung, Akzentfarben, Start der Anwendungen, Ton, Netzwerk,
APT-Sicherheitsquellen und Hardware. Der QEMU-Test prüft die Präsenz der
Programme, keine interaktive Bedienung.

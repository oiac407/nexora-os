# NEXORA OS · 0.1 Alpha – Foundation

**Your system. Your possibilities.** Experimentelles amd64-Live-System auf Debian 13
(trixie, main) mit KDE Plasma 6 und APT. Noch kein getestetes Produktivsystem.
Zuerst in einer VM ohne Festplatte ausprobieren. Der Quellstand enthält keine fertige ISO.

## Lokaler Build

Empfohlen wird eine frische Debian-13-VM mit root, 4 CPU-Kernen, 8 GiB RAM,
25 GiB freiem Platz auf ext4, Internetzugang und erlaubten Mounts und chroots.
Nur auf eigener vorhandener Hardware ohne Zusatzkosten ausführen. Die folgenden
Befehle installieren Pakete in der Build-VM. Skripte und Hooks vorher prüfen.

Mit Git klonen oder jetzt das Quell-ZIP
entpacken und im Projektverzeichnis beginnen.

    git clone https://github.com/oiac407/nexora-os.git
    cd nexora-os

    tests/check.sh
    sudo apt-get update
    sudo apt-get install --no-install-recommends $(cat build/dependencies) qemu-system-x86 python3
    sudo unshare --mount --propagation private scripts/build.sh
    sudo chown -R "$(id -u):$(id -g)" out
    (cd out && sha256sum -c SHA256SUMS)
    tests/boot.sh

Erwartete Ausgabe unter **out/**

* NEXORA-OS-0.1-alpha-amd64.iso und SHA256SUMS
* build.log, build-report.txt mit Version, packages.txt, boot.txt, live.txt
* test-report.txt, serial.log und nach Möglichkeit desktop.png

Build läuft in work/. Bei einem Fehler build.log prüfen. Bei Mount-Fehlern eine
vollwertige Debian-VM verwenden. Sicherheitsfunktionen aktiv lassen. Bei
Platzmangel die VM auf bereits vorhandenem Speicher vergrößern. Für einen
erneuten Build ein frisches Verzeichnis nehmen. Paketstände ändern sich mit den
Debian-Updates. Der Codename ist fest, die ISO ist nicht bitidentisch reproduzierbar.

## GitHub Actions und Kosten

Der Workflow läuft nur manuell auf main in einem öffentlichen Repository.
Unter Actions → Foundation ISO → Run workflow auf main einmal starten.
Die beiden optionalen Speicherwege sind standardmäßig deaktiviert.

* **Release-Entwurf** speichert ISO und Prüfsumme vor dem Boot-Test.
  Der Testbericht und, falls möglich, ein Bildschirmfoto folgen danach.
  Mit Schreibzugriff unter [Releases](https://github.com/oiac407/nexora-os/releases)
  den passenden Entwurf öffnen. Die ISO und SHA256SUMS herunterladen.
  Der Entwurf bleibt unveröffentlicht. Für den Download ist keine Veröffentlichung nötig.
  Ein Entwurf kann auch bei fehlgeschlagenem Boot-Test vorliegen.
  Die [Größengrenze pro Datei](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases)
  liegt bei unter 2 GiB. Für diesen Weg benötigt der Workflow contents: write.
* **Actions-Artefakte** nur nach bestätigter Kostenfreiheit und mit gesperrter
  bezahlter Nutzung aktivieren. Dann innerhalb eines Tages unter Artifacts
  die Berichte und nach erfolgreichem Test das ISO-Paket herunterladen.

Ohne Speicheroption wird die ISO beim Ende des Jobs verworfen. Der Test läuft
ohne Netzwerk im Gast mit KVM oder TCG. Keine automatische Veröffentlichung,
kein Cache. Vor jedem Test Prüfsumme und Prüfbericht kontrollieren.

Laut [GitHub-Abrechnung](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
sind Standardrunner in öffentlichen Repositories kostenlos. Die
[Limits](https://docs.github.com/en/actions/reference/limits) nennen für GitHub Free
500 MB Artefaktspeicher. Eine KDE-ISO kann mehrere GiB benötigen. Prüfe vor jedem
Lauf im Konto die gültigen Freigrenzen, vorhandene Belegung und die effektive
Kostensperre. Ein Tag Aufbewahrung garantiert keine Kostenfreiheit. Auch der
freie Platz auf dem Standardrunner kann unter 12 GiB liegen. Dann bricht der Build ab.

Für spätere Releases bei Bedarf lokal in Teile unter 2 GiB zerlegen.

    cd out
    split -b 1900M -d NEXORA-OS-0.1-alpha-amd64.iso nexora.part-
    sha256sum nexora.part-* > PARTSUMS

In einem leeren Downloadverzeichnis mit allen Teilen und beiden Prüfsummendateien

    sha256sum -c PARTSUMS && cat nexora.part-* > NEXORA-OS-0.1-alpha-amd64.iso
    sha256sum -c SHA256SUMS

## Ausprobieren

In QEMU oder VirtualBox 2 vCPUs und mindestens 4 GiB RAM wählen, ISO als
optisches Medium einlegen, BIOS und UEFI getrennt testen. Interaktiv etwa mit

    qemu-system-x86_64 -m 4096 -smp 2 -nic none -boot d -cdrom out/NEXORA-OS-0.1-alpha-amd64.iso

Für einen Live-USB nach erfolgreichem VM-Test einen leeren USB-Stick mit genügend
Platz verwenden. In GNOME Laufwerke den Stick anhand Modell, Seriennummer und
Größe prüfen, „Laufwerksabbild wiederherstellen“ wählen, ISO auswählen und erst
nach Sicherung bestätigen. Dabei gehen alle Daten auf dem Ziel verloren.
Auswerfen und per Firmware-Bootmenü starten. Kein Installer, keine Persistenz.
Secure Boot und reale Hardware sind ungeprüft. Nur freie Firmware in main,
daher können WLAN oder Grafik fehlen. Bei Problemen zurück zur VM.

## Desktop und Sicherheit

Welcome startet bei der Anmeldung und ist über das Menü erreichbar. Experience
kombiniert Dock, Arbeitsflächen, CPU-Anzeige und Systemabschnitt mit Lautstärke
und Netzwerk. Dock bietet ein globales Menü für kompatible Apps. Taskbar
verwendet ein einzelnes Panel. Der Wechsel ersetzt alle Panels, auch bei
mehreren Monitoren. Weitere Widgets über den Plasma-Bearbeitungsmodus.
Sicherungen stehen unter ~/.local/state/nexora/. Zur Wiederherstellung
abmelden und die gewünschten gesicherten Dateien über eine Textkonsole nach
~/.config/ kopieren. Vor dem Ausschalten extern sichern. Helle und dunkle
Breeze-Farben mit eigenen Hintergründen gelten für den Desktop, Welcome bleibt dunkel.

Automatische Live-Anmeldung mit lokalen Verwaltungsrechten. Nur auf
vertrauenswürdigen Geräten benutzen. Keine eigene Telemetrie, keine Cloud-Anmeldung.
Debian-Sicherheitsquellen sind aktiviert. Für Updates sudo apt update und
sudo apt upgrade verwenden. Für dauerhafte Korrekturen die ISO neu bauen.
Vorinstallierte Drittprogramme haben eigene Datenschutzregeln.

## Grenzen und Roadmap

Siehe [Prüfbericht](docs/status.md). Die erste Sitzung, Panelgrößen, App-Menüs,
SDDM, Audio, Grafik, Netzwerk und Programmstarts müssen in der VM geprüft werden.
ISO und zugehörige Checksummen entstehen erst beim Build. Eine Prüfsumme allein
belegt keine Herkunft. Eigener Code und Grafiken unter MIT, siehe LICENSE und
THIRD_PARTY_NOTICES.md für Pflichten vor einer Weitergabe.

0.1 Foundation · 0.2 Experience mit Installer · 0.3 Modular mit App Center ·
0.4 Smart System · 0.5 Intelligence (optional lokal) · 0.9 Release Candidate
mit Hardware- und Sicherheitstests · 1.0 Public Release mit Website.

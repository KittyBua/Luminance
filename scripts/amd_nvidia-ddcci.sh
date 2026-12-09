#!/usr/bin/env bash
set -euo pipefail

echo "=== Starte DDC/CI-Einrichtung für Luminance ==="

# 1. Kernel-Modul i2c-dev laden und dauerhaft aktivieren
echo "[1/4] Lade Kernel-Modul 'i2c-dev'..."
sudo modprobe i2c-dev
echo "i2c-dev" | sudo tee /etc/modules-load.d/i2c-dev.conf > /dev/null

# 2. Systemgruppe 'i2c' erstellen (falls noch nicht vorhanden)
echo "[2/4] Prüfe/Erstelle Systemgruppe 'i2c'..."
if ! getent group i2c > /dev/null; then
    sudo groupadd --system i2c
    echo " -> Gruppe 'i2c' wurde erstellt."
else
    echo " -> Gruppe 'i2c' existiert bereits."
fi

# 3. Aktuellen Benutzer zur Gruppe hinzufügen
echo "[3/4] Füge Benutzer '$USER' zur Gruppe 'i2c' hinzu..."
sudo usermod -aG i2c "$USER"

# 4. udev-Regel erstellen und sofort neu laden
echo "[4/4] Erstelle udev-Regel und aktualisiere Geräteberechtigungen..."
echo 'KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"' | sudo tee /etc/udev/rules.d/45-ddcutil-i2c.rules > /dev/null
sudo udevadm control --reload-rules
sudo udevadm trigger

echo ""
echo "=== Einrichtung abgeschlossen! ==="
echo "WICHTIG: Bitte melde dich jetzt einmal ab und wieder an (oder starte den PC neu),"
echo "damit die neue Gruppenmitgliedschaft für '$USER' aktiv wird."

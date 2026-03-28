#!/bin/bash
WIDGET_DIR="plasma-shelly"
WIDGET_ID="org.kde.plasma.shellydimmer"

echo "=== Shelly Dimmer Widget – Plasma 6 Installer ==="

if ! command -v kpackagetool6 &>/dev/null; then
    echo "FEHLER: kpackagetool6 nicht gefunden."
    exit 1
fi

if kpackagetool6 --type Plasma/Applet --show "$WIDGET_ID" &>/dev/null; then
    echo "Upgrade..."
    kpackagetool6 --type Plasma/Applet --upgrade "$WIDGET_DIR"
else
    echo "Neuinstallation..."
    kpackagetool6 --type Plasma/Applet --install "$WIDGET_DIR"
fi

if [ $? -eq 0 ]; then
    echo "✓ Fertig! Widget unter 'Shelly Dimmer' in den Miniprogrammen."
    echo ""
    echo "Deinstallieren:"
    echo "  kpackagetool6 --type Plasma/Applet --remove $WIDGET_ID"
else
    echo "FEHLER bei der Installation."
    exit 1
fi

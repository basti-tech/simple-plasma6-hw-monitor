#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$SCRIPT_DIR/package"
PLUGIN_ID="com.basti.hwmonitor"

RELOAD=false
UNINSTALL=false
AUTO_DETECT=false

for arg in "$@"; do
  case "$arg" in
    --reload|-r) RELOAD=true ;;
    --uninstall|-u) UNINSTALL=true ;;
    --auto-detect|-a) AUTO_DETECT=true ;;
    --help|-h)
      echo "Usage: $0 [--auto-detect] [--reload] [--uninstall]"
      echo "  --auto-detect, -a   Auto-detect GPU, NVMe, RAM & fan sensors for this PC"
      echo "  --reload, -r        Restart plasmashell after install/upgrade"
      echo "  --uninstall, -u     Remove the plasmoid"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if "$UNINSTALL"; then
  kpackagetool6 --type Plasma/Applet --remove "$PLUGIN_ID"
  echo "Removed $PLUGIN_ID."
else
  if kpackagetool6 --type Plasma/Applet --show "$PLUGIN_ID" >/dev/null 2>&1; then
    kpackagetool6 --type Plasma/Applet --upgrade "$PKG_DIR"
  else
    kpackagetool6 --type Plasma/Applet --install "$PKG_DIR"
  fi

  if "$AUTO_DETECT"; then
    "$SCRIPT_DIR/detect-sensors.sh" --apply
  fi
fi

if "$RELOAD"; then
  systemctl --user restart plasma-plasmashell.service
  echo "Reloaded plasmashell."
fi

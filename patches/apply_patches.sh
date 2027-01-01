#!/usr/bin/env bash
set -euo pipefail

DECODED_DIR="$1"

echo "[*] Applying sample visual patches in: $DECODED_DIR"

# Contoh 1: Copy drawable/XML override kalau kamu taruh di patches/res_override/
if [ -d "patches/res_override" ]; then
  cp -rf patches/res_override/* "$DECODED_DIR/res/"
fi

# Contoh 2: Ubah nilai dimens tertentu jika ada (aman/idempoten)
DIMENS="$DECODED_DIR/res/values/dimens.xml"
if [ -f "$DIMENS" ]; then
  python3 - "$DIMENS" <<'PY'
import sys, xml.etree.ElementTree as ET
path = sys.argv[1]
tree = ET.parse(path)
root = tree.getroot()
targets = {
    "qs_panel_padding_top": "24dp",
    "rounded_slider_corner_radius": "28dp",
}
changed = False
for elem in root.findall("dimen"):
    name = elem.attrib.get("name")
    if name in targets:
        elem.text = targets[name]
        changed = True
if changed:
    tree.write(path, encoding="utf-8", xml_declaration=True)
PY
fi

echo "[*] Patch selesai."

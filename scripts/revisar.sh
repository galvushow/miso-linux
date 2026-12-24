#!/bin/bash
# Revisa la receta sin descargar ni construir nada
source "$(dirname "$0")/comun.sh"
for f in "$RAIZ"/scripts/*.sh "$RAIZ/config/sistema.conf" "$RAIZ/sistema/etc/skel/.config/openbox/autostart" "$RAIZ/sistema/usr/share/miso/inicio" "$RAIZ"/{sistema,usb}/usr/*bin/* "$RAIZ"/paquetes/*; do bash -n "$f"; done
grub-script-check "$RAIZ/config/grub.cfg"
grub-script-check "$RAIZ/config/arranque.cfg"
python3 - "$RAIZ" <<'PY'
import pathlib, sys, xml.dom.minidom
r = pathlib.Path(sys.argv[1]); compile((r / "scripts/fondo.py").read_text(), "fondo.py", "exec")
try:
    import yaml
    for f in [*(r / "usb/etc/calamares").rglob("*.conf"), *(r / "usb/etc/calamares").rglob("*.desc")]: yaml.safe_load(f.read_text())
except ImportError: print("(sin python3-yaml: no reviso el instalador)")
for f in (r / "sistema").rglob("*.xml"): xml.dom.minidom.parse(str(f))
PY
rep="$(paquetes | sort | uniq -d)"; [ -z "$rep" ] || fallo "paquetes repetidos: $rep"
echo "Receta correcta: $(paquetes | wc -l) paquetes pedidos"

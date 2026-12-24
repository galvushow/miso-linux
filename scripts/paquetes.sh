#!/bin/bash
# Mete lo nuestro en paquetes .deb: asi un MiSO instalado lo actualiza como todo
source "$(dirname "$0")/comun.sh"
D="$SALIDA/deb"; rm -rf "$D"; mkdir -p "$D"
lista() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$RAIZ/config/paquetes/$1.list" | paste -sd, | sed 's/,/, /g'; }
hacer() { # nombre carpeta descripcion campos...
    local n="$1" c="$RAIZ/$2" d="$3" t="$D/$1"; shift 3
    cp -r "$c" "$t"
    if [ "$n" = miso-sistema ]; then
        install -Dm644 "$SALIDA/fondo.png" "$t/usr/share/backgrounds/miso/fondo.png"
        # El control de volumen no viene en español
        mkdir -p "$t/usr/lib" "$t/usr/share/locale/es/LC_MESSAGES"
        python3 "$RAIZ/scripts/mo.py" "$RAIZ/paquetes/pnmixer.es.po" "$t/usr/share/locale/es/LC_MESSAGES/pnmixer.mo"
        printf 'NAME="%s"\nPRETTY_NAME="%s %s"\nVERSION_ID="%s"\nID=%s\nID_LIKE=debian\nVERSION_CODENAME=%s\n' \
            "$NOMBRE" "$NOMBRE" "$VERSION" "$VERSION" "$ID" "$SUITE" > "$t/usr/lib/os-release"
    else
        sed -i -e "s/@NOMBRE@/$NOMBRE/" -e "s/@VERSION@/$VERSION/" "$t/etc/calamares/branding/miso/branding.desc"
    fi
    chmod -R u=rwX,go=rX "$t"; find "$t"/usr/{bin,sbin,libexec} -type f -exec chmod 755 {} + 2>/dev/null || true
    [ ! -d "$t/etc/sudoers.d" ] || chmod 440 "$t"/etc/sudoers.d/*
    mkdir -p "$t/DEBIAN"
    { echo "Package: $n"; echo "Version: $VERSION"; echo "Architecture: all"; echo "Maintainer: $NOMBRE <miso@localhost>"
      echo "Section: metapackages"; echo "Priority: optional"; printf '%s\n' "$@"; echo "Description: $d"; } > "$t/DEBIAN/control"
    ( cd "$t"; find etc -type f -printf '/%p\n' | sort ) > "$t/DEBIAN/conffiles"
    for g in preinst postinst postrm; do [ ! -e "$RAIZ/paquetes/$n.$g" ] || install -m755 "$RAIZ/paquetes/$n.$g" "$t/DEBIAN/$g"; done
    dpkg-deb --root-owner-group -Zxz --build "$t" "$D/${n}_${VERSION}_all.deb" >/dev/null
    rm -rf "$t"
}
hacer miso-sistema sistema "Escritorio, ajustes y programas de $NOMBRE" "Depends: $(lista escritorio)" "Recommends: $(lista apps)" "Conflicts: cups-browsed"
hacer miso-usb usb "Version USB de $NOMBRE: probar e instalar" "Depends: miso-sistema, $(lista instalador)"
ls -lh "$D"/*.deb

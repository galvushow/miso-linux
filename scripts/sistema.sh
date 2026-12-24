#!/bin/bash
# Descarga Debian, instala los paquetes y aplica lo nuestro. Deja build/sistema.tar
source "$(dirname "$0")/comun.sh"
"$RAIZ/scripts/herramientas.sh"
"$RAIZ/scripts/descargar.sh"
"$RAIZ/scripts/paquetes.sh"

# apt trabaja como otro usuario y no puede leer dentro de una carpeta personal
PUB="$(mktemp -d)"; trap 'rm -rf "$PUB"' EXIT
chmod 755 "$PUB"
install -m644 "$LLAVES" "$PUB/debian.gpg"
LLAVES="$PUB/debian.gpg"

aviso "Construyendo $NOMBRE $VERSION ($SUITE, $ARQ)"
mmdebstrap --mode=unshare --variant=minbase --architectures="$ARQ" --format=tar \
    --aptopt='Apt::Install-Recommends "false"' \
    --dpkgopt='force-unsafe-io' \
    --include="$(paquetes | sort -u | paste -sd,)" \
    --skip=download/empty --skip=essential/unlink \
    --setup-hook='mkdir -p "$1"/var/cache/apt/archives' \
    --setup-hook="sync-in '$SALIDA/paquetes' /var/cache/apt/archives" \
    --customize-hook="copy-in '$RAIZ/config/sistema.conf' '$RAIZ/scripts/personalizar.sh' '$SALIDA/deb' /tmp" \
    --customize-hook='chroot "$1" bash /tmp/personalizar.sh' \
    --customize-hook='rm -rf "$1"/tmp/personalizar.sh "$1"/tmp/sistema.conf "$1"/tmp/deb' \
    "$SUITE" "$SALIDA/sistema.tar.parte" - < <(fuentes)
ajenos="$(tar --numeric-owner -tvf "$SALIDA/sistema.tar.parte" | awk '$2 ~ /^1000\// && $6 !~ /^\.\/(home|var\/mail|var\/spool\/mail)\// {print $6}')"
[ -z "$ajenos" ] || fallo "archivos del sistema a nombre del usuario: $ajenos"
mv "$SALIDA/sistema.tar.parte" "$SALIDA/sistema.tar"

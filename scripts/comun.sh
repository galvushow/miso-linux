# Se carga con "source" desde los demas scripts
set -euo pipefail
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SALIDA="$RAIZ/build"
source "$RAIZ/config/sistema.conf"
ISO="$SALIDA/$ID-linux-$VERSION-$ARQ.iso"
aviso() { printf '\n== %s\n' "$*"; }
fallo() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
paquetes() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$RAIZ"/config/paquetes/*.list; }

LLAVES="$SALIDA/llaves/usr/share/keyrings/debian-archive-keyring.gpg"
# Llaves oficiales de Debian: con ellas se comprueba la firma de cada paquete
llaves() {
    [ ! -s "$LLAVES" ] || return 0
    source "$RAIZ/config/llaves.conf"
    mkdir -p "$SALIDA"
    curl -fsS --proto '=https' -o "$SALIDA/llaves.deb" "$ESPEJO/$LLAVES_RUTA"
    echo "$LLAVES_SHA256  $SALIDA/llaves.deb" | sha256sum -c --quiet || fallo "las llaves no coinciden"
    dpkg-deb -x "$SALIDA/llaves.deb" "$SALIDA/llaves"
}
fuentes() {
    local comp="main contrib non-free-firmware" op="[arch=$ARQ signed-by=$LLAVES]"
    echo "deb $op $ESPEJO $SUITE $comp"
    echo "deb $op $ESPEJO $SUITE-updates $comp"
    echo "deb $op $ESPEJO_SEGURIDAD $SUITE-security $comp"
}

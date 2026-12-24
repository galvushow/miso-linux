#!/bin/bash
# Pone la version actual en el sitio de actualizaciones (rama gh-pages, firmada).
# --sin-subir: lo deja listo en build/sitio sin enviarlo
# --solo-indice: no añade version, solo rehace y firma el indice
source "$(dirname "$0")/comun.sh"
LLAVE="${MISO_FIRMA:-$HOME/.miso-firma}"; SITIO="$SALIDA/sitio"; DEB="miso-sistema_${VERSION}_all.deb"
[ -d "$LLAVE" ] || fallo "falta la llave de firma en $LLAVE (recuperala de tu copia; no crees otra)"
export GNUPGHOME="$LLAVE"
cmp -s <(gpg --export) "$RAIZ/sistema/usr/share/keyrings/miso.gpg" || fallo "la llave no es la que llevan los MiSO instalados"
cd "$RAIZ"
rm -rf "$SITIO"; git worktree prune
git fetch -q origin gh-pages:refs/remotes/origin/gh-pages 2>/dev/null || true
if git rev-parse -q --verify origin/gh-pages >/dev/null; then
    git worktree add -q --force -B gh-pages "$SITIO" origin/gh-pages
else # primera vez, o un ensayo que no se subio
    git branch -qD gh-pages 2>/dev/null || true
    git worktree add -q --detach "$SITIO"; git -C "$SITIO" checkout -q --orphan gh-pages; git -C "$SITIO" rm -rfq .
fi
if [ "${1:-}" != --solo-indice ]; then
    [ ! -e "$SITIO/pool/$DEB" ] || fallo "la version $VERSION ya esta publicada: sube VERSION en config/sistema.conf"
    scripts/paquetes.sh
    mkdir -p "$SITIO/pool"; cp "$SALIDA/deb/$DEB" "$SITIO/pool/"
fi
cd "$SITIO"
# Con las tres ultimas versiones basta
ls pool/*.deb | sort -V | head -n -3 | xargs -r rm -f
I=dists/estable/main/binary-amd64; rm -rf dists; mkdir -p "$I"/by-hash/{SHA256,SHA512}
apt-ftparchive packages pool > "$I/Packages"; gzip -9nk "$I/Packages"
apt-ftparchive -o APT::FTPArchive::Release::Origin=MiSO -o APT::FTPArchive::Release::Label=MiSO \
    -o APT::FTPArchive::Release::Suite=estable -o APT::FTPArchive::Release::Codename=estable \
    -o APT::FTPArchive::Release::Architectures=amd64 -o APT::FTPArchive::Release::Components=main \
    -o APT::FTPArchive::Release::Acquire-By-Hash=yes release dists/estable > /tmp/miso-release.$$
for f in "$I"/Packages*; do
    cp "$f" "$I/by-hash/SHA256/$(sha256sum < "$f" | cut -d' ' -f1)"
    cp "$f" "$I/by-hash/SHA512/$(sha512sum < "$f" | cut -d' ' -f1)"
done
mv /tmp/miso-release.$$ dists/estable/Release
gpg --batch --yes --clearsign -o dists/estable/InRelease dists/estable/Release
gpg --batch --yes -abo dists/estable/Release.gpg dists/estable/Release
gpgv --keyring "$RAIZ/sistema/usr/share/keyrings/miso.gpg" dists/estable/InRelease 2>/dev/null >/dev/null || fallo "la firma no es valida"
touch .nojekyll
cat > index.html <<H
<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>MiSO Linux</title>
<body style="background:#111826;color:#e8eef7;font-family:sans-serif;max-width:40em;margin:4em auto;padding:0 1em">
<h1>MiSO Linux</h1><p>De aquí bajan sus actualizaciones los MiSO instalados. Versión actual: <b>$VERSION</b>.</p>
<p><a style="color:#6cb2ff" href="https://github.com/galvushow/miso-linux">Código</a></p></body></html>
H
git add -A; git commit -qm "MiSO Linux $VERSION"
echo "Listo: $NOMBRE $VERSION, firmado, en $SITIO"
[ "${1:-}" != --sin-subir ] || exit 0
git push origin gh-pages
echo "Publicado. Los MiSO instalados lo veran en unos minutos."

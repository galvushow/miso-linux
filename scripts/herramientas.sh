#!/bin/bash
# Comprueba que esta todo lo necesario para construir. No instala nada.
source "$(dirname "$0")/comun.sh"
falta=()
quiere() { command -v "$1" >/dev/null || falta+=("$2"); }
quiere mmdebstrap mmdebstrap
quiere newuidmap uidmap
quiere dpkg-deb dpkg
quiere mksquashfs squashfs-tools
quiere xorriso xorriso
quiere mformat mtools
quiere grub-mkimage grub-common
quiere python3 python3
quiere qemu-system-x86_64 qemu-system-x86
[ -d /usr/lib/grub/i386-pc ] || falta+=(grub-pc-bin)
[ -d /usr/lib/grub/x86_64-efi ] || falta+=(grub-efi-amd64-bin)
[ ${#falta[@]} = 0 ] || fallo "faltan paquetes. Instalalos con: sudo apt install ${falta[*]}"
echo "Herramientas: completas"

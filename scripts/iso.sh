#!/bin/bash
# Convierte build/sistema.tar en una ISO que arranca desde USB, en BIOS y en UEFI
source "$(dirname "$0")/comun.sh"
TAR="${1:-$SALIDA/sistema.tar}"; DESTINO="${2:-$ISO}"
[ -s "$TAR" ] || fallo "no existe $TAR (ejecuta antes: make sistema)"
D="$(mktemp -d "$SALIDA/iso.XXXXXX")"; trap 'rm -rf "$D"' EXIT
R="$D/raiz"
mkdir -p "$R"/{live,boot/grub,EFI/BOOT} "$D/nucleo"

aviso "Kernel"
tar -xf "$TAR" -C "$D/nucleo" --wildcards './boot/vmlinuz-*' './boot/initrd.img-*'
mv "$D"/nucleo/boot/vmlinuz-* "$R/live/vmlinuz"
mv "$D"/nucleo/boot/initrd.img-* "$R/live/initrd.img"

aviso "Comprimiendo el sistema"
# "unshare -r": la carpeta raiz tiene que ser del administrador, no de quien construye
# zstd y no xz: ocupa algo mas, pero un procesador de 2008 lo lee mucho mas rapido
unshare -r mksquashfs - "$R/live/filesystem.squashfs" -tar -root-mode 755 -comp zstd -Xcompression-level 19 -b 256K -no-progress -quiet < "$TAR"

aviso "Arranque"
sed "s/@NOMBRE@/$NOMBRE/g" "$RAIZ/config/grub.cfg" > "$R/boot/grub/grub.cfg"
MODULOS=(iso9660 fat part_msdos part_gpt search search_fs_file search_label normal configfile linux
         echo test ls cat halt reboot sleep minicmd all_video gfxterm)
grub-mkimage -O i386-pc-eltorito -c "$RAIZ/config/arranque.cfg" -p /boot/grub \
    -o "$R/boot/grub/bios.img" biosdisk vbe vga "${MODULOS[@]}"
grub-mkimage -O x86_64-efi -c "$RAIZ/config/arranque.cfg" -p /boot/grub \
    -o "$R/EFI/BOOT/BOOTX64.EFI" efi_gop efi_uga linuxefi "${MODULOS[@]}"
truncate -s 4M "$D/efi.img"
mformat -i "$D/efi.img" -v MISO-EFI ::
mmd -i "$D/efi.img" ::/EFI ::/EFI/BOOT
mcopy -i "$D/efi.img" "$R/EFI/BOOT/BOOTX64.EFI" ::/EFI/BOOT/

aviso "ISO"
# Reparto MBR y no GPT: hay BIOS antiguas que no arrancan un USB con GPT.
# partition_offset hace que el sistema quede en la primera particion y no ocupe
# el disco entero: sin eso, Linux no deja crear al lado la de lo guardado.
xorriso -as mkisofs -r -J -joliet-long -V MISO_LINUX -o "$DESTINO.parte" \
    --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img -partition_offset 16 --mbr-force-bootable \
    -append_partition 2 0xef "$D/efi.img" \
    -b boot/grub/bios.img -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
    -eltorito-alt-boot -e --interval:appended_partition_2:all:: -no-emul-boot \
    "$R" > "$SALIDA/iso.log" 2>&1 || { tail "$SALIDA/iso.log"; fallo "xorriso"; }
mv "$DESTINO.parte" "$DESTINO"
( cd "$(dirname "$DESTINO")" && sha256sum "$(basename "$DESTINO")" > "$(basename "$DESTINO").sha256" )
ls -lh "$DESTINO"

#!/bin/bash
# Prueba el sistema. Todos menos "nuevo" imitan un PC de 2008: Core 2 Duo y 2 GB
source "$(dirname "$0")/comun.sh"
[ -s "$ISO" ] || fallo "no existe $ISO (ejecuta antes: make iso)"
viejo=(-machine pc -cpu core2duo -smp 2 -m "${RAM:-2048}")
cd=(-cdrom "$ISO" -boot d)
case "${1:-viejo}" in
    viejo) pc=("${viejo[@]}" "${cd[@]}") ;;
    nuevo) pc=(-machine q35 -cpu max -smp 4 -m "${RAM:-4096}" -bios /usr/share/ovmf/OVMF.fd "${cd[@]}") ;;
    usb)
        USB="$SALIDA/usb.img"
        if [ ! -e "$USB" ]; then
            echo "Creando un USB simulado de 8 GB en $USB (borralo para empezar de cero)"
            cp "$ISO" "$USB.parte"; truncate -s 8G "$USB.parte"; mv "$USB.parte" "$USB"
        fi
        pc=("${viejo[@]}" -device usb-ehci,id=ehci -drive "file=$USB,if=none,id=usb,format=raw"
            -device usb-storage,bus=ehci.0,drive=usb,removable=on,bootindex=0) ;;
    instalar|disco)
        DISCO="$SALIDA/disco.qcow2"
        [ -e "$DISCO" ] || { [ "$1" = instalar ] || fallo "primero: make run-instalar"; qemu-img create -q -f qcow2 "$DISCO" 30G; }
        pc=("${viejo[@]}" -drive "file=$DISCO,format=qcow2"); [ "$1" = disco ] || pc+=("${cd[@]}") ;;
    *) fallo "uso: qemu.sh viejo|nuevo|usb|instalar|disco" ;;
esac
PANTALLA="${PANTALLA:-1600x900}"
acel=(-accel tcg); [ -w /dev/kvm ] && acel=(-accel kvm)
# Con Wayland, la ventana de QEMU se cierra a veces en Windows ("Protocol error")
[ -z "${DISPLAY:-}" ] || export GDK_BACKEND=x11
exec qemu-system-x86_64 "${pc[@]}" "${acel[@]}" -vga std \
    -global VGA.xres="${PANTALLA%x*}" -global VGA.yres="${PANTALLA#*x}" \
    -nic user,model=e1000 -usb -device usb-tablet "${@:2}"

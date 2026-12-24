#!/bin/bash
# Se ejecuta DENTRO del sistema nuevo, con los paquetes ya instalados
set -euo pipefail
source /tmp/sistema.conf
export DEBIAN_FRONTEND=noninteractive

# Identidad
echo "$ID" > /etc/hostname
printf '127.0.0.1 localhost\n127.0.1.1 %s\n::1 localhost ip6-localhost ip6-loopback\n' "$ID" > /etc/hosts

# Fuera las fuentes de construir. El paquete miso-sistema trae la suya
rm -f /etc/apt/sources.list /etc/apt/sources.list.d/*

# Lo nuestro, como paquetes. Todo lo que necesitan ya esta instalado
dpkg -i /tmp/deb/miso-*.deb
cp /usr/share/miso/zramswap /etc/default/zramswap

# Fuentes de paquetes con las llaves propias del sistema, no las de construir
cat > /etc/apt/sources.list.d/debian.sources <<FIN
Types: deb
URIs: $ESPEJO
Suites: $SUITE $SUITE-updates
Components: main contrib non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg

Types: deb
URIs: $ESPEJO_SEGURIDAD
Suites: $SUITE-security
Components: main contrib non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
FIN

# Idioma, teclado y hora
# La lista completa, comentada: el instalador activa ahi el idioma que se elija. Si no
# lo encuentra, lo deja puesto sin crearlo y programas como rofi no abren
sed 's/^/# /' /usr/share/i18n/SUPPORTED > /etc/locale.gen
sed -i -e "s/^# \($IDIOMA UTF-8\)/\1/" -e 's/^# \(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen
grep -q "^$IDIOMA UTF-8" /etc/locale.gen
locale-gen
echo "LANG=$IDIOMA" > /etc/default/locale
printf 'XKBMODEL="pc105"\nXKBLAYOUT="%s"\nXKBVARIANT=""\nXKBOPTIONS=""\nBACKSPACE="guess"\n' "$TECLADO" > /etc/default/keyboard
ln -sf "/usr/share/zoneinfo/$ZONA" /etc/localtime
echo "$ZONA" > /etc/timezone

# Usuario de la version USB: entra solo y sin clave. El instalador lo borra, quita
# el paquete miso-usb (que le da los permisos) y crea uno con clave.
useradd -m -s /bin/bash -c "$NOMBRE" "$USUARIO"
for g in sudo audio video plugdev netdev lpadmin scanner; do
    ! getent group "$g" >/dev/null || usermod -aG "$g" "$USUARIO"
done
passwd -d "$USUARIO"
passwd -l root
visudo -cf /etc/sudoers.d/miso-usb
# Icono para instalar, a la vista en el escritorio
install -d -o "$USUARIO" -g "$USUARIO" "/home/$USUARIO/Escritorio" "/home/$USUARIO/.config/libfm"
install -m755 -o "$USUARIO" -g "$USUARIO" /usr/share/applications/miso-instalar.desktop "/home/$USUARIO/Escritorio/"
printf '[config]\nquick_exec=1\n' > "/home/$USUARIO/.config/libfm/libfm.conf"
chown "$USUARIO:$USUARIO" "/home/$USUARIO/.config/libfm/libfm.conf"

systemctl enable lightdm NetworkManager zramswap
update-initramfs -u -k all

# Ajustes que solo eran para construir. El de apt impediria que una version nueva
# de MiSO trajera programas nuevos
rm -f /etc/dpkg/dpkg.cfg.d/99mmdebstrap /etc/apt/apt.conf.d/99mmdebstrap

# La carpeta de paquetes llega con el dueño de quien construye
chown 0:0 /var/cache/apt/archives
rm -f /var/cache/apt/archives/lock

# Limpieza: cada copia nueva genera su propia identidad
: > /etc/machine-id
rm -f /var/lib/dbus/machine-id /etc/ssh/ssh_host_*

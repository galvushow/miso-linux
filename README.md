# MiSO Linux

Sistema propio, elegante y liviano, montado sobre Debian 13 (64 bits). Pensado
para que un PC de hacia 2008 vuelva a servir para el dia a dia.

`miso-linux` es un nombre provisional: se cambia en `config/sistema.conf`.

## Construirlo

Una sola vez, en Ubuntu:

    sudo apt install mmdebstrap uidmap grub-efi-amd64-bin

Despues:

    make iso        # descarga Debian, instala todo y deja build/*.iso
    make run        # lo prueba como un PC de 2008: Core 2 Duo y 2 GB de RAM
    make run-nuevo  # lo prueba como un PC moderno, con UEFI
    make run-usb    # lo prueba desde un USB simulado de 8 GB, que puede guardar
    make run-instalar  # PC simulado con un disco duro vacio, para instalarlo
    make run-disco     # arranca lo instalado ahi, sin USB

No hace falta ser administrador para construir. `make revisar` comprueba la
receta sin descargar nada.

## Instalarlo en un PC

1. Grabar la ISO en un USB (ver abajo) y arrancar el PC desde el.
2. Elegir **Instalar en este computador**. "Borrar disco" elimina todo lo que
   haya en ese disco; "Instalar junto a" conserva el otro sistema.
3. Al terminar, reiniciar y sacar el USB.

El sistema instalado pide clave y no lleva nada de la version USB.

## Actualizarlo

- Los arreglos de seguridad de Debian se instalan solos cada dia.
- **Actualizar MiSO**, en el menu, instala todo lo pendiente.
- MiSO busca solo si hay una version nueva: un minuto despues de encender y cada tres
  horas (`miso-buscar`). Si la hay, sale un aviso y un boton en la barra. El boton se
  queda hasta que se actualiza; el aviso, si se cierra, vuelve a la media hora
  (`miso-avisar`). No la instala sin permiso.
- Lo nuestro va en el paquete `miso-sistema` (`make paquetes`). Para publicar una
  version nueva: subir `VERSION` en `config/sistema.conf` y `make publicar`.
- Los MiSO instalados la buscan en <https://galvushow.github.io/miso-linux>
  (rama `gh-pages`) y solo aceptan lo firmado con nuestra llave.
- La llave privada esta en `~/.miso-firma`, fuera del proyecto. **Hay que guardar
  una copia**: sin ella los MiSO ya instalados no aceptan mas versiones, y quien
  la tenga puede publicar en su nombre.
- Los MiSO 0.2 no conocen ese sitio: hay que instalarles una vez a mano el
  paquete `miso-sistema` 0.3 o posterior.

## Usarlo desde un USB

Hace falta uno de 4 GB o mas. **Grabar la ISO borra todo lo que tenga.** En
Rufus hay que elegir el modo **imagen DD**; con el modo ISO arranca, pero no
puede guardar.

La primera vez pregunta si quieres que el USB recuerde tus cosas. Si aceptas,
crea en el espacio libre la particion `MISO-DATOS`, y desde el siguiente
arranque se conservan archivos, ajustes, claves del wifi y programas. No va
cifrada. En el menu de arranque hay una opcion para entrar sin usar lo guardado.

## Donde esta cada cosa

| Ruta | Que es |
|---|---|
| `config/sistema.conf` | Nombre, version, idioma, teclado y zona horaria |
| `config/paquetes/*.list` | Programas que trae el sistema |
| `config/grub.cfg` | Menu de arranque |
| `sistema/` | Paquete `miso-sistema`: tema, panel, atajos, actualizar |
| `usb/` | Paquete `miso-usb`: bienvenida, instalador y guardado. No se instala en el disco |
| `scripts/personalizar.sh` | Ajustes que se hacen dentro del sistema nuevo |

## Decisiones

- **X11 con Openbox**, sin efectos: es lo que mejor va con graficas antiguas.
- **Memoria comprimida** (zram, la mitad de la RAM): se nota con 1 o 2 GB.
- **zstd en vez de xz** al comprimir: la ISO ocupa algo mas, pero un procesador
  viejo la lee mucho mas rapido.
- La version USB entra sola, sin clave y con permisos de administrador. El
  instalador tendra que crear un usuario con clave y quitar ese permiso.
- **Reparto MBR y el sistema en la primera particion**: hay BIOS antiguas que no
  arrancan de GPT, y si el sistema ocupa el disco entero Linux no deja usar el
  resto del USB.
- El sistema no abre los discos del PC al arrancar: solo busca `MISO-DATOS`.
- **Sin disquetera**: muchas placas anuncian una que no existe y daba error al
  abrirla. Si hace falta, `sudo modprobe floppy`.
- `miso-guardar-crear` nunca toca particiones que no sean la suya.

## Estado

Probado en QEMU el 24-dic-2026:

- [x] Arranca en BIOS (Core 2 Duo, 1 y 2 GB de RAM) y en UEFI
- [x] Escritorio, buscador, archivos, terminal, Firefox, red y `apt update`
- [x] Ningun servicio fallando; se apaga desde el menu
- [x] Memoria usada: 370 MB con el escritorio y la terminal abiertos. Con 1 GB
      y Firefox abierto quedan unos 390 MB disponibles
- [ ] Prueba en un PC real desde USB: en un portatil HP arranca con escritorio y
      wifi, instalado en el disco y actualizado de 0.3 a 0.4 por internet; faltan
      sonido y velocidad
- [x] El USB guarda archivos y programas al apagar (USB simulado). Si la
      preparacion se corta a medias, se puede repetir; si hay particiones
      ajenas, no las toca
- [ ] Irse la luz con el sistema en uso: sin probar
- [ ] Cifrar lo guardado con una clave (opcional)
- [x] Instalador en el disco: BIOS y UEFI, con 1 GB de RAM y al lado de otro
      sistema (probado con otro MiSO; con Windows, sin probar)
- [x] Un MiSO instalado recibe una version nueva de `miso-sistema` (repositorio
      de prueba local)
- [x] Repositorio de actualizaciones publico y firmado: dos MiSO 0.3 instalados
      bajaron de ahi una version nueva, con un programa nuevo incluido
- [x] Aviso y boton de version nueva, hasta actualizar; paso de 0.3 a 0.4 (en QEMU)
- [x] Instalar en el idioma de otro pais (es_MX): el menu abre. Hasta la 0.4 no
      abria; la 0.5 tambien arregla los ya instalados (en QEMU)
- [x] Calendario en el reloj, barra de volumen, Acerca de MiSO y toque en el
      panel tactil (en QEMU, con un panel simulado)
- [x] Tienda de MiSO, capturas de pantalla, fotos y calendario que se cierra solo
      (en QEMU)
- [x] Barra con clic derecho (anclar, quitar, mover, cerrar) y actualizar sin reiniciar
      (en QEMU)
- [ ] Brillo, Bluetooth, imprimir y escanear: faltan en un PC real, QEMU no los tiene
- [ ] Arranque seguro (Secure Boot): hay que desactivarlo en PCs modernos
- [ ] Asistente de IA y apps propias, con ideas de Mi SO

## Tienda

El catalogo es `sistema/usr/share/miso/tienda.json`: para agregar un programa basta con
otra entrada. La ventana (`miso-tienda`) no es administradora; instala y quita
`miso-tienda-apt`, que solo acepta programas del catalogo.

## Barra

Lo que cada usuario ancla esta en `~/.config/miso/barra`, y `miso-recargar` arma con eso la
barra a partir de `sistema/usr/share/miso/tint2rc`. `miso-actualizar` llama a `miso-recargar`
al terminar. Si cambia `rc.xml`, hay que agregar en `miso-recargar` la huella del anterior.

## Notas

- En unos 75 arranques en QEMU 6.2, dos se quedaron en negro y uno se detuvo al
  empezar. El ultimo se inspecciono atascado: estaba dentro del BIOS del simulador
  (SeaBIOS) leyendo el USB, antes de cargar el kernel. De los otros no hay registro.
  Si pasa en un PC real, hay que investigarlo.
- La pantalla simulada es de 1600x900; se cambia con `PANTALLA=1280x720 make run`.
- `make run` va mucho mas rapido (25 s hasta el escritorio, en vez de unos 3 minutos) si tu usuario esta en el grupo `kvm`
  (`sudo usermod -aG kvm $USER` y volver a abrir WSL).
- Los paquetes descargados se guardan en `build/paquetes`; `make clean` los borra.

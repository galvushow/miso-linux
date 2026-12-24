.PHONY: ayuda revisar herramientas sistema iso paquetes publicar run run-nuevo run-usb run-instalar run-disco clean

ayuda:
	@echo "make revisar    comprueba la receta, sin descargar nada"
	@echo "make iso        construye el sistema completo (descarga paquetes de Debian)"
	@echo "make run        lo prueba como un PC de 2008 (RAM=1024 para 1 GB)"
	@echo "make run-nuevo  lo prueba como un PC moderno, con UEFI"
	@echo "make run-usb    lo prueba desde un USB simulado de 8 GB, que puede guardar"
	@echo "make run-instalar  PC simulado con un disco duro vacio, para instalar"
	@echo "make run-disco     arranca lo que instalaste ahi, sin USB"
	@echo "make publicar   sube la version actual al sitio de actualizaciones"
	@echo "make clean      borra lo construido"

revisar:
	@scripts/revisar.sh

herramientas:
	@scripts/herramientas.sh

build/fondo.png: scripts/fondo.py
	@mkdir -p build
	python3 scripts/fondo.py $@

sistema: revisar build/fondo.png
	scripts/sistema.sh

iso: sistema
	scripts/iso.sh

run:
	scripts/qemu.sh viejo

run-nuevo:
	scripts/qemu.sh nuevo

run-usb:
	scripts/qemu.sh usb

run-instalar:
	scripts/qemu.sh instalar

run-disco:
	scripts/qemu.sh disco

paquetes: build/fondo.png
	scripts/paquetes.sh

publicar: revisar build/fondo.png
	scripts/publicar.sh

clean:
	rm -rf build

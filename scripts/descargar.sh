#!/bin/bash
# Descarga los paquetes a build/paquetes, sin ser administrador y comprobando las
# firmas. Asi construir otra vez no vuelve a bajarlo todo.
source "$(dirname "$0")/comun.sh"
A="$SALIDA/apt"
mkdir -p "$SALIDA/paquetes/partial" "$A"/{lists/partial,conf,cache}
llaves

fuentes > "$A/conf/sources.list"
: > "$A/status"
cat > "$A/apt.conf" <<FIN
Dir::Etc::sourcelist "$A/conf/sources.list";
Dir::Etc::sourceparts "/dev/null";
Dir::Etc::preferencesparts "/dev/null";
Dir::Etc::trusted "/dev/null";
Dir::Etc::trustedparts "/dev/null";
Dir::State::lists "$A/lists";
Dir::State::status "$A/status";
Dir::State::extended_states "$A/extendido";
Dir::Cache "$A/cache";
Dir::Cache::archives "$SALIDA/paquetes";
APT::Architecture "$ARQ";
APT::Architectures "$ARQ";
APT::Install-Recommends "false";
APT::Get::AllowUnauthenticated "false";
Acquire::Languages "none";
Acquire::Retries "3";
FIN
export APT_CONFIG="$A/apt.conf"
aviso "Lista de paquetes"
apt-get update -q
aviso "Paquetes"
mapfile -t P < <(paquetes | sort -u)
apt-get install -y -q --download-only apt '?essential' '?priority(required)' "${P[@]}"
apt-get autoclean -q >/dev/null
du -sh "$SALIDA/paquetes"

#!/usr/bin/env bash
# Arma el zip jugable para Windows a partir de src/:
#   1. baja la imagen oficial de Pharo 9.0 y la máquina virtual 9.0.22 (con SHA-256 fijos),
#   2. carga el código con Metacello y corre las pruebas SUnit,
#   3. guarda LaConquista.image con el menú principal abierto,
#   4. empaqueta LaConquista-Windows-x64.zip (VM de Windows + imagen + temas + Jugar.bat).
#
# Corre en Linux (es lo que usa la CI) o en WSL: la imagen es la misma en todas las plataformas.
#
#   scripts/construir.sh [carpeta de salida]      (por defecto, build/)
set -euo pipefail

RAIZ=$(cd "$(dirname "$0")/.." && pwd)
SALIDA=${1:-$RAIZ/build}
mkdir -p "$SALIDA/descargas"
SALIDA=$(cd "$SALIDA" && pwd)
DESCARGAS=$SALIDA/descargas

ARCHIVOS="https://files.pharo.org"
IMAGEN_ZIP="$ARCHIVOS/get-files/90/pharo64.zip"
IMAGEN_SHA=ef3943fff6a3e589cba54ac1af3b630c0e8d4873653cab826ad8f519c8c97a82
VM_LINUX_ZIP="$ARCHIVOS/vm/pharo-spur64-headless/Linux-x86_64/PharoVM-9.0.22-421845e-Linux-x86_64-bin.zip"
VM_LINUX_SHA=fb51fa21d460ec3227c7cf7ff890b27152e67645c54a88de389c67e17e5a9a70
VM_WINDOWS_ZIP="$ARCHIVOS/vm/pharo-spur64-headless/Windows-x86_64/PharoVM-9.0.22-421845e1-Windows-x86_64-bin.zip"
VM_WINDOWS_SHA=c2b99e973d3e1d4dbb7c3c17603a95b085e70d97808b5317aa756cbf1653ac57

# Baja un archivo una sola vez (queda en descargas/) y verifica su SHA-256.
bajar() {
	local url=$1 sha=$2 destino=$DESCARGAS/$(basename "$1")
	[ -f "$destino" ] || curl -fsSL -o "$destino" "$url"
	echo "$sha  $destino" | sha256sum -c --quiet
	echo "$destino"
}

IMAGEN=$(bajar "$IMAGEN_ZIP" "$IMAGEN_SHA")
VM_LINUX=$(bajar "$VM_LINUX_ZIP" "$VM_LINUX_SHA")
VM_WINDOWS=$(bajar "$VM_WINDOWS_ZIP" "$VM_WINDOWS_SHA")

# Imagen de trabajo, con los temas y las imágenes del menú al lado (el juego los busca ahí)
TRABAJO=$SALIDA/imagen
rm -rf "$TRABAJO" && mkdir -p "$TRABAJO" && cd "$TRABAJO"
unzip -q "$IMAGEN"
mv Pharo9.0-SNAPSHOT-64bit-*.image Pharo.image
mv Pharo9.0-SNAPSHOT-64bit-*.changes Pharo.changes
unzip -q "$VM_LINUX" -d vm
cp -r "$RAIZ/assets/temas" "$RAIZ"/assets/*.png .
PHARO=$TRABAJO/vm/pharo

"$PHARO" Pharo.image metacello install "tonel://$RAIZ/src" BaselineOfLaConquista
"$PHARO" Pharo.image test --fail-on-failure "A-TRABAJOPARADIGMAS-Tests"
"$PHARO" Pharo.image save LaConquista
# Cierra las ventanas que trae Pharo (la de bienvenida) y deja solo el menú del juego.
# Sin pantalla Pharo achica la ventana al abrirla, así que se le devuelve su tamaño de 800x600.
"$PHARO" LaConquista.image eval --save "| menu | World submorphs do: [ :m | m isSystemWindow ifTrue: [ m delete ] ]. WelcomeInterface open. menu := World submorphs detect: [ :m | m isSystemWindow ]. menu extent: 800 @ 600; position: 40 @ 40. menu extent"

# Carpeta que va en el zip
PAQUETE=$SALIDA/LaConquista
rm -rf "$PAQUETE" "$SALIDA/LaConquista-Windows-x64.zip" && mkdir -p "$PAQUETE"
unzip -q "$VM_WINDOWS" -d "$PAQUETE/vm" -x '*.dll.a' 'TestLibrary.dll'
cp LaConquista.image LaConquista.changes Pharo9.0-64bit-*.sources "$PAQUETE"
cp -r temas ./*.png "$PAQUETE"
cp "$RAIZ/scripts/windows/Jugar.bat" "$RAIZ/scripts/windows/LEEME.txt" "$PAQUETE"
cd "$SALIDA" && zip -qr LaConquista-Windows-x64.zip LaConquista
echo "Listo: $SALIDA/LaConquista-Windows-x64.zip"

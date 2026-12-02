#!/bin/sh
# Genera los temas extra copiando el tema "main" y aplicando el estilo de cada uno.
# Uso: sh tools/generar-temas.sh   (desde la raiz del repositorio)
set -e
T=driveRoot/rvloader/themes
for d in extras/temas/*/; do
    n=$(basename "$d")
    rm -rf "$T/$n"
    cp -r "$T/main" "$T/$n"
    cp -r "$d"* "$T/$n/"
    echo "Tema generado: $n"
done

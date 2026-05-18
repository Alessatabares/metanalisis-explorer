#!/usr/bin/env bash
# Crea una exploración nueva desde _template.
# Uso: ./scripts/new-exploration.sh "<campo libre>"
#
# Genera: exploraciones/YYYY-MM-DD-<slug>/  con todos los archivos del template
#         + 00-prompt.md rellenado con el campo, la fecha y el slug.

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Uso: $0 \"<campo de interés>\""
    echo "Ejemplo: $0 \"SGLT2 en MACE en diabetes tipo 2\""
    exit 1
fi

CAMPO="$1"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/_template"
EXPLORACIONES="$ROOT/exploraciones"

if [[ ! -d "$TEMPLATE" ]]; then
    echo "ERROR: no se encuentra $TEMPLATE — ¿estás en metanalisis-explorer?"
    exit 1
fi

FECHA="$(date +%Y-%m-%d)"

# Slug: lowercase, sin acentos (aproximado vía iconv), espacios→guiones, sin caracteres raros
SLUG="$(echo "$CAMPO" \
    | iconv -f utf-8 -t ascii//TRANSLIT 2>/dev/null \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g' \
    | cut -c1-50)"

if [[ -z "$SLUG" ]]; then
    echo "ERROR: no pude generar un slug válido del campo dado."
    exit 1
fi

DEST="$EXPLORACIONES/$FECHA-$SLUG"

if [[ -e "$DEST" ]]; then
    echo "ERROR: ya existe $DEST"
    echo "Si quieres regenerar, bórrala primero o usa un slug distinto."
    exit 1
fi

cp -r "$TEMPLATE" "$DEST"
rm -f "$DEST/03-notes/.gitkeep" "$DEST/04-viz/.gitkeep"

# Rellena 00-prompt.md con los datos
PROMPT_FILE="$DEST/00-prompt.md"
sed -i \
    -e "s|<SLUG>|$FECHA-$SLUG|g" \
    -e "s|<FECHA>|$FECHA|g" \
    -e "s|<CAMPO>|$CAMPO|g" \
    "$PROMPT_FILE"

echo "✓ Exploración creada: $DEST"
echo ""
echo "Siguientes pasos:"
echo "  cd \"$DEST\""
echo "  # en Claude Code:"
echo "  /explore-topic"
echo ""
echo "(O corre los átomos uno por uno: /scope-landscape → /scope-axes → ...)"

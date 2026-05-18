#!/usr/bin/env bash
# Promueve una exploración con veredicto GO al workflow metaanalisis-template.
# Uso: ./scripts/promote.sh <slug-exploracion> <nombre-proyecto>
#
# Ejemplo:
#   ./scripts/promote.sh 2026-05-17-sglt2-mace-diabetes meta-sglt2-mace-t2dm
#
# Qué hace:
#   1. Verifica que 06-feasibility.md tenga veredicto GO
#   2. Llama a ../metanalisis-optimization/scripts/new-project.sh <proyecto>
#   3. Copia 01-landscape.md + 02-axes.yaml + 06-feasibility.md a projects/<proyecto>/exploracion-source/
#   4. Pre-rellena protocolo con la PICO elegida (si está en 06-feasibility.md)
#   5. Anota en promoted/log.md
#   6. Marca la exploración con .promoted

set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Uso: $0 <slug-exploracion> <nombre-proyecto>"
    echo "Ejemplo: $0 2026-05-17-sglt2-mace-diabetes meta-sglt2-mace-t2dm"
    exit 1
fi

SLUG="$1"
PROYECTO="$2"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXPLORACION="$ROOT/exploraciones/$SLUG"
OPTIM_ROOT="$ROOT/../metaanalisis-template"
NEW_PROJECT_SH="$OPTIM_ROOT/scripts/new-project.sh"

# === 1. Validaciones ===
if [[ ! -d "$EXPLORACION" ]]; then
    echo "ERROR: no existe la exploración $EXPLORACION"
    exit 1
fi

if [[ -e "$EXPLORACION/.promoted" ]]; then
    echo "ERROR: esta exploración ya fue promovida (existe .promoted)."
    echo "Si quieres re-promover a un proyecto distinto, borra $EXPLORACION/.promoted primero."
    exit 1
fi

FEASIBILITY="$EXPLORACION/06-feasibility.md"
if [[ ! -f "$FEASIBILITY" ]]; then
    echo "ERROR: falta 06-feasibility.md — corre /scope-feasibility primero."
    exit 1
fi

# Extrae veredicto del frontmatter
VEREDICTO="$(grep -E '^veredicto:' "$FEASIBILITY" | head -1 | sed -E 's/^veredicto:\s*//; s/\s*$//')"
if [[ "$VEREDICTO" != "GO" ]]; then
    echo "ERROR: veredicto del gate = '$VEREDICTO' (esperado: GO)."
    echo "Solo exploraciones con veredicto GO pueden promoverse."
    echo "Si es PIVOT: refina la pregunta y re-corre /scope-feasibility."
    echo "Si es NO-GO: mueve a archive/ (no promuevas)."
    exit 1
fi

if [[ ! -x "$NEW_PROJECT_SH" ]]; then
    echo "ERROR: no encuentro $NEW_PROJECT_SH (o no es ejecutable)"
    echo "Verifica que metaanalisis-template esté en $OPTIM_ROOT"
    exit 1
fi

# === 2. Crear proyecto en metanalisis-optimization ===
echo "→ Creando proyecto $PROYECTO en metaanalisis-template..."
(cd "$OPTIM_ROOT" && ./scripts/new-project.sh "$PROYECTO")

PROYECTO_DIR="$OPTIM_ROOT/projects/$PROYECTO"
if [[ ! -d "$PROYECTO_DIR" ]]; then
    echo "ERROR: new-project.sh no creó $PROYECTO_DIR"
    exit 1
fi

# === 3. Copiar semilla ===
SEED="$PROYECTO_DIR/exploracion-source"
mkdir -p "$SEED"
cp "$EXPLORACION/01-landscape.md" "$SEED/"
cp "$EXPLORACION/02-axes.yaml" "$SEED/"
cp "$EXPLORACION/06-feasibility.md" "$SEED/"
cp "$EXPLORACION/05-candidate-questions.md" "$SEED/" 2>/dev/null || true
cp "$EXPLORACION/00-prompt.md" "$SEED/exploracion-prompt.md"

echo "✓ Semilla copiada a $SEED/"

# === 4. Pre-rellenar protocolo con la PICO elegida ===
# Extrae la pregunta evaluada del frontmatter de 06-feasibility.md
PREGUNTA="$(grep -E '^pregunta_evaluada:' "$FEASIBILITY" | head -1 | sed -E 's/^pregunta_evaluada:\s*"?//; s/"?\s*$//')"
PROTOCOLO="$PROYECTO_DIR/protocolo/protocolo.md"
if [[ -f "$PROTOCOLO" ]] && [[ -n "$PREGUNTA" ]]; then
    # Añade nota arriba del protocolo apuntando a la fuente y la pregunta
    TMP="$(mktemp)"
    {
        echo "<!-- Protocolo seed-generado desde metanalisis-explorer/$SLUG el $(date +%Y-%m-%d). -->"
        echo "<!-- Pregunta del gate: $PREGUNTA -->"
        echo "<!-- Ver exploracion-source/ para landscape, ejes y feasibility completos. -->"
        echo ""
        cat "$PROTOCOLO"
    } > "$TMP"
    mv "$TMP" "$PROTOCOLO"
    echo "✓ Pre-anotación añadida a $PROTOCOLO"
fi

# === 5. Log de promoción ===
LOG="$ROOT/promoted/log.md"
if [[ ! -f "$LOG" ]]; then
    cat > "$LOG" <<EOF
# Registro de promociones

Exploraciones que cruzaron el gate y se promovieron a metanalisis-optimization.

| Fecha | Exploración | Proyecto destino | Pregunta |
|---|---|---|---|
EOF
fi
echo "| $(date +%Y-%m-%d) | $SLUG | $PROYECTO | $PREGUNTA |" >> "$LOG"

# === 6. Marcar exploración ===
cat > "$EXPLORACION/.promoted" <<EOF
fecha_promocion: $(date +%Y-%m-%d)
proyecto_destino: $PROYECTO
ruta_destino: $PROYECTO_DIR
pregunta: $PREGUNTA
EOF

echo ""
echo "✓ Promoción completa."
echo ""
echo "  Exploración: $EXPLORACION (marcada .promoted, no se borra)"
echo "  Proyecto:    $PROYECTO_DIR"
echo "  Log:         $LOG"
echo ""
echo "Siguientes pasos en metaanalisis-template:"
echo "  cd \"$PROYECTO_DIR\""
echo "  # editar protocolo/protocolo.md con la PICO completa"
echo "  # luego /prisma-search para arrancar el paso 2 PRISMA"

---
name: scope-viz
description: Paso 4 del scoping. Genera visualizaciones del landscape — PNG estáticos commitables + 1 HTML navegable interactivo del mapa de ejes. Output → 04-viz/*.
---

# /scope-viz

Genera **5 visualizaciones** a partir de `01-landscape.md` y `02-axes.yaml`. Todo se hace con Python — usa el `.venv` local del repo (`/home/alessa/projects/metanalisis-explorer/.venv/bin/python`).

## Pre-condición

- `01-landscape.md` y `02-axes.yaml` deben existir y estar llenos.
- Python venv con matplotlib, plotly, pandas, pyyaml disponible en `.venv/`.

## Outputs

| Archivo | Tipo | Qué muestra |
|---|---|---|
| `04-viz/01-timeline.png` | matplotlib | Publicaciones por año (barras), con marcas de eventos (guidelines, drogas) |
| `04-viz/02-design-mix.png` | matplotlib | Stacked bar o pie de diseños (RCT, cohorte, etc.) |
| `04-viz/03-n-distribution.png` | matplotlib | Histograma del tamaño muestral de los top papers |
| `04-viz/04-geography.png` | matplotlib | Top 10 países por k papers, bar horizontal |
| `04-viz/05-axes-map.html` | **plotly** | **Mapa interactivo de ejes × niveles con k por celda**, navegable |

## Cómo generar cada una

Escribe un script `04-viz/_make_viz.py` que:

1. Carga `02-axes.yaml` con `yaml.safe_load`.
2. Parsea las tablas de `01-landscape.md` (regex sobre las tablas Markdown).
3. Genera las 5 figuras con código mínimo legible — sin frameworks complicados.
4. Guarda con `bbox_inches='tight', dpi=150`.

### Detalles de `05-axes-map.html` (la única interactiva)

Usa **plotly heatmap** con:
- Eje Y: ejes del YAML (`P-poblacion`, `I-intervencion`, ...)
- Eje X: niveles dentro de cada eje (concatenados — verás filas con distinto número de columnas con celdas vacías)
- Color: `k_estudios`
- Hover: muestra `papers_ejemplo` por celda
- Anotaciones en celdas: combinaciones densas (marcadas con ⬛) y gaps (⚠)

Si la heatmap es fea por número desigual de niveles, usa **plotly sunburst** alternativo: jerarquía campo → eje → nivel → k.

## Reglas duras

- **PNG van a git, HTML va a git.** Ambos son artefactos legítimos.
- **No commitear `_scratch/`** — añadido al `.gitignore`.
- **El script `_make_viz.py` se queda en `04-viz/`** y también va a git (reproducibilidad).
- **Si falta `01-landscape.md` o `02-axes.yaml`**, no inventes datos: falla con mensaje claro.
- **No abras el HTML automáticamente**. Solo informa: "Visualizaciones en `04-viz/`. Abre `04-viz/05-axes-map.html` en el navegador para explorar interactivamente. Para continuar: `/scope-questions`."

## Plantilla de `_make_viz.py`

```python
"""
Genera las 5 visualizaciones del paso 4 del scoping.
Lee 01-landscape.md y 02-axes.yaml de la carpeta actual.
"""
from pathlib import Path
import re
import yaml
import pandas as pd
import matplotlib.pyplot as plt
import plotly.express as px

ROOT = Path(__file__).resolve().parent.parent
LANDSCAPE = ROOT / "01-landscape.md"
AXES = ROOT / "02-axes.yaml"
OUT = ROOT / "04-viz"
OUT.mkdir(exist_ok=True)

# === 1. Carga ===
axes = yaml.safe_load(AXES.read_text())
landscape_txt = LANDSCAPE.read_text()

# === 2. Timeline ===
# (parsear tabla "Distribución temporal" del landscape.md)
# matplotlib bar plot año vs k, guardar como 01-timeline.png

# === 3. Design mix ===
# (parsear tabla "Distribución por diseño")
# stacked bar o pie, guardar como 02-design-mix.png

# === 4. N distribution ===
# (parsear columna "n" de tabla "Top papers")
# histograma, guardar como 03-n-distribution.png

# === 5. Geography ===
# (parsear "Distribución geográfica")
# bar horizontal, guardar como 04-geography.png

# === 6. Axes map (plotly) ===
rows = []
for eje in axes["ejes"]:
    for nivel in eje["niveles"]:
        rows.append({
            "eje": eje["id"],
            "nivel": nivel["nombre"],
            "k": nivel["k_estudios"],
            "heterogeneidad": eje["heterogeneidad_clinica"],
        })
df = pd.DataFrame(rows)

fig = px.sunburst(
    df,
    path=["eje", "nivel"],
    values="k",
    color="heterogeneidad",
    color_discrete_map={"baja": "#2ecc71", "moderada": "#f39c12", "alta": "#e74c3c"},
    title=f"Mapa de ejes — {axes['campo']}",
)
fig.write_html(OUT / "05-axes-map.html", include_plotlyjs="cdn")

print(f"✓ Visualizaciones generadas en {OUT}/")
```

(El script real debe estar completo — esta plantilla muestra estructura.)

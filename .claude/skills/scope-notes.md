---
name: scope-notes
description: Paso 3 del scoping. Genera una nota por sub-tema/nodo del árbol de ejes, lista para vivir en Obsidian con tags y links cruzados. Output → 03-notes/*.md.
---

# /scope-notes

Crea una nota Markdown por cada nodo declarado en `02-axes.yaml` bajo `nodos_obsidian:`. Cada nota es **navegable en Obsidian** y enlaza con las demás.

## Pre-condición

`02-axes.yaml` debe existir con sección `nodos_obsidian` no vacía. Si no: `/scope-axes` primero.

## Qué generar

Por cada `id` en `nodos_obsidian`:

- Archivo: `03-notes/<id>.md`
- Frontmatter YAML con tags `#explorer/<slug>`, `#explorer/axis/<eje>`
- Cuerpo con 4 secciones fijas (ver plantilla abajo)
- Links Obsidian `[[otro-nodo]]` a nodos relacionados (mismo eje, eje complementario)
- Citas de papers por DOI tomados de `01-landscape.md` y `02-axes.yaml`

## Plantilla por nota

```markdown
---
nodo: <id>
exploracion: <slug>
eje: <P-poblacion | I-intervencion | ...>
nivel: "<nombre del nivel del eje>"
k_estimado: <N>
tags: ["#explorer/<slug>", "#explorer/axis/<eje>"]
---

# <Título humano del nodo>

> Capturando la dimensión "<nivel>" del eje **<eje>** en la exploración de <campo>.

## Qué cubre este nodo

(2-3 líneas. Qué tipo de estudios caen aquí, qué los distingue de nodos hermanos.)

## Papers representativos

(3-5 papers de este nivel, formato `- [10.XXXX/abc] Año — primera-autora — hallazgo en 1 línea`. DOI clickable.)

## Relación con otros nodos

- **Mismo eje (hermanos)**: [[otro-nivel-mismo-eje]], [[...]]
- **Combinaciones densas que lo incluyen**: [[combinacion-X]]
- **Gap relacionado**: [[gap-Y]] (si aplica)

## Notas para la pregunta candidata

(¿Este nodo da por sí solo para una pregunta? ¿O solo en combinación con otros? ¿Cuál sería su PICO mínima?)
```

## Nodos especiales (no son ejes, son derivados)

Además de los nodos por nivel de eje, genera:

- **Una nota por `combinaciones_densas`** del YAML, con plantilla similar pero la sección "Papers representativos" muestra los papers que cumplen todos los niveles de la combinación.
- **Una nota por `gaps`** del YAML, con frontmatter `tipo: gap` y sección "Por qué importa este gap" (es la base de cualquier "se necesita más investigación" futuro).

## Reglas duras

- **Un archivo por nodo, nunca un mega-archivo.** Obsidian es grafo, no documento lineal.
- **Links con `[[id]]`, no rutas relativas.** Obsidian resuelve por nombre.
- **Filenames = id exacto del YAML.** Sin espacios, sin acentos.
- **Cita por DOI** en lugar de "el estudio de X et al.".
- Al terminar, lista los archivos creados y dile a la usuaria: "Notas en `03-notes/`. Abre el vault de Obsidian para navegarlas. Para continuar: `/scope-viz`."

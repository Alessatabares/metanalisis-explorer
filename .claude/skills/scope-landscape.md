---
name: scope-landscape
description: Paso 1 del scoping. Mapea el landscape de un campo: cuántos papers hay, qué diseños, qué años, qué países. Output → 01-landscape.md.
---

# /scope-landscape

Construye una vista panorámica del campo dado. Output **único**: `01-landscape.md` en la exploración actual.

## Entrada

- Lee el campo de `00-prompt.md` si no se pasa explícitamente.
- Si la usuaria pasa un campo en el comando, ese tiene prioridad y actualiza `00-prompt.md`.

## Búsquedas a hacer (en orden, paraleliza cuando puedas)

1. **openalex** (`mcp__openalex__search_works`):
   - Query con los términos del campo
   - Filtros: últimos 10 años, type=article|review
   - Pide: count total, distribución por año, top conceptos, distribución por país (institution country)
   - Anota el `count` total devuelto antes de paginar

2. **biomcp** (`mcp__biomcp__article_searcher` o `mcp__biomcp__search`):
   - Query equivalente en PubMed
   - Filtros: últimos 10 años, study designs (RCT, cohort, case-control)
   - Pide los 20-30 papers más relevantes y citados

3. **biomcp ClinicalTrials** (`mcp__biomcp__trial_searcher`):
   - Mismos términos del campo
   - Filtra trials en curso o completados últimos 5 años
   - Útil para predecir si vendrán más datos pronto (señal de "esperar 1 año")

4. **Consensus** (`mcp__claude_ai_Consensus__search`):
   - 1 sola query con la pregunta más amplia del campo
   - Sirve para detectar si ya hay consenso (señal NO-GO temprana)

## Output: `01-landscape.md`

Genera un archivo con esta estructura exacta:

```markdown
---
exploracion: <slug-carpeta>
fecha_landscape: <YYYY-MM-DD>
campo: "<copiado de 00-prompt.md>"
fuentes_consultadas: [openalex, pubmed, clinicaltrials, consensus]
---

# Landscape: <campo>

## Volumen
- **openalex**: <N> works totales, <N> en últimos 10 años
- **pubmed**: <N> articles, <N> RCTs en últimos 10 años
- **clinicaltrials.gov**: <N> trials registrados, <N> completados, <N> en curso

## Distribución temporal
| Año | Papers | Notas |
|---|---|---|
| 2026 | ... | ... |
| 2025 | ... | ... |
| ... | ... | ... |

(Identifica años de salto — un pico suele ser una guideline nueva, una droga aprobada, una pandemia, etc. Anota la causa probable.)

## Distribución por diseño
| Diseño | k aprox |
|---|---|
| RCT | ... |
| Cohorte prospectiva | ... |
| Cohorte retrospectiva | ... |
| Case-control | ... |
| Cross-sectional | ... |
| Case reports/series | ... |

## Distribución geográfica
(Top 10 países por número de publicaciones)

## Top papers (por relevancia + citaciones)

| # | DOI | Año | Diseño | n | Hallazgo principal |
|---|---|---|---|---|---|
| 1 | 10.XXXX/... | ... | ... | ... | ... |
| ... |

(Mínimo 20 papers. Si el campo tiene <20 papers relevantes, eso ES la señal.)

## Síntesis preliminar (Consensus)

(Resumen 2-3 párrafos de qué dice Consensus sobre la pregunta amplia del campo, citando los papers numerados arriba.)

## Señales tempranas para el gate

- **k esperado** (estimación gruesa de estudios elegibles): ...
- **¿Existe SR/MA Cochrane <3 años?**: SÍ/NO + cita si existe
- **¿Pico reciente de publicaciones?** (indicador de campo activo): SÍ/NO
- **¿Trials en curso que terminarán <2 años?** (indicador de "esperar"): SÍ/NO
- **¿Diseños predominantes compatibles entre sí?**: SÍ/NO

## Para el siguiente paso (/scope-axes)

(Lista 5-8 dimensiones que detectaste varían entre estudios. Esto alimenta el paso 2.)
```

## Reglas duras

- **Cita papers por DOI**, no por título suelto. Si no hay DOI, anótalo como `[no-doi]`.
- **No inventes counts**. Si un MCP falla, anota "MCP no disponible" en esa fila — no rellenes con estimaciones.
- **No clasifiques diseño si no lo confirma el abstract** o los metadatos. Usa "unclear" antes que adivinar.
- **No avances al paso 2 automáticamente.** Termina y dile a la usuaria: "Landscape listo en `01-landscape.md`. Revísalo. Para continuar: `/scope-axes`."

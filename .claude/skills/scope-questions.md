---
name: scope-questions
description: Paso 5 del scoping. Propone 3-5 preguntas PICO candidatas extraídas del mapa de ejes y combinaciones densas. Output → 05-candidate-questions.md.
---

# /scope-questions

A partir de `02-axes.yaml` (combinaciones densas + gaps) genera **3-5 preguntas PICO concretas** que el campo soporta. Cada una con su k esperado y su justificación.

## Pre-condición

`02-axes.yaml` debe tener sección `combinaciones_densas` no vacía. Si no: `/scope-axes` primero.

## Estrategia para generar preguntas

1. **Cada combinación densa con k_estimado ≥ 5 es candidata directa.** Conviértela a PICO formal.
2. **Cada gap puede ser una pregunta** si tiene volumen mínimo (k≥5). Si k<5, NO es pregunta de meta-análisis — es de scoping review o investigación primaria.
3. **Diversifica los outcomes.** No generes 5 preguntas que solo difieren en el outcome del mismo PICO base — eso es pereza.
4. **Una pregunta DEBE ser pivote-ready**: una versión más estrecha y otra más ancha de tu favorita.

## Output: `05-candidate-questions.md`

```markdown
---
exploracion: <slug>
fecha: <YYYY-MM-DD>
fuente: 02-axes.yaml
n_preguntas: 4
---

# Preguntas candidatas — <campo>

## Pregunta 1 — <título corto>

**PICO formal:**
- **P**: ...
- **I**: ...
- **C**: ...
- **O** (primario): ...
- **O** (secundarios): ...

**k esperado**: <N> estudios (basado en combinación densa "<descripcion>")

**Por qué esta pregunta:**
(1 párrafo: qué hueco llena, por qué importa clínicamente, qué decisión cambia.)

**Riesgos detectados antes del gate:**
- Heterogeneidad clínica de eje [...]: alta — podría requerir subgrupos
- ¿Existe SR Cochrane reciente? (verificar en /scope-feasibility)

**Variantes pivot-ready:**
- *Más estrecho*: limitar a (...) — k esperado: ...
- *Más ancho*: incluir (...) — k esperado: ...

---

## Pregunta 2 — <título corto>

(igual estructura)

---

## Pregunta 3 — <título corto>

(igual estructura)

---

## Comparación rápida

| # | Título | k esperado | Hetero clínica | Riesgo SR previo |
|---|---|---|---|---|
| 1 | ... | 12 | moderada | bajo |
| 2 | ... | 8 | alta | medio |
| 3 | ... | 15 | baja | alto (hay Cochrane 2024) |
| 4 | ... | 6 | moderada | bajo |

## Recomendación tentativa

(Cuál pregunta recomiendas pasar al gate primero, y por qué — pero la decisión es de la usuaria.)
```

## Reglas duras

- **PICO completo, no medio PICO.** Si no puedes redactar C (comparador), la pregunta no está madura.
- **k esperado se justifica desde el YAML**, no se adivina.
- **3-5 preguntas, ni más ni menos.** Una sola pregunta = no estás explorando, dos= insuficiente diversidad, seis+ = ruido.
- Al terminar, pide a la usuaria: "Preguntas en `05-candidate-questions.md`. Elige una (o pivotea) y pásala al gate: `/scope-feasibility \"<pregunta>\"`".

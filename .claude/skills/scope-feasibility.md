---
name: scope-feasibility
description: Paso 6 (gate) del scoping. Evalúa una pregunta concreta contra 5 criterios duros y emite veredicto GO / PIVOT / NO-GO. Output → 06-feasibility.md.
---

# /scope-feasibility "<pregunta>"

Aplica el gate de viabilidad a UNA pregunta PICO concreta. Output **único**: `06-feasibility.md` con veredicto justificado.

## Entrada

- Argumento: la pregunta elegida (en lenguaje natural o referenciando "Pregunta N de 05-candidate-questions.md").
- Si no se pasa, lee `05-candidate-questions.md` y pregunta a la usuaria cuál evaluar.

## Los 5 criterios duros

El gate **no es opinable**. Cada criterio se evalúa con datos concretos:

### Criterio 1 — k de estudios primarios similares

Búsqueda específica en PubMed (vía biomcp) con los términos de la PICO formal, filtrando últimos 10 años. Cuenta los que cumplen los 4 PICO components, no solo el tema general.

- **GO**: k ≥ 10
- **PIVOT**: k entre 5 y 9
- **NO-GO**: k < 5

### Criterio 2 — Existencia de SR/MA previo reciente

Busca en:
- Cochrane Library (vía Consensus o búsqueda directa)
- PROSPERO (registros de protocolos en curso)
- PubMed con filtro `[publication type] systematic review`

- **GO**: no existe MA/SR reciente, O existe pero es >3 años y desactualizado
- **PIVOT**: existe SR <3 años pero con gaps claros (nuevos outcomes, nueva intervención, nueva población)
- **NO-GO**: existe Cochrane o SR de alta calidad <3 años cubriendo exactamente la pregunta

### Criterio 3 — Compatibilidad de diseños

De los k estudios del criterio 1, ¿qué fracción comparte diseño?

- **GO**: ≥70% mismo diseño (ej. todo RCT)
- **PIVOT**: mezcla razonable que admite análisis separados (ej. 60% RCT + 30% cohorte prospectiva)
- **NO-GO**: solo case-reports/series, o mezcla incoherente

### Criterio 4 — Heterogeneidad clínica predicha

Mira el `02-axes.yaml`: los ejes de la PICO elegida, ¿tienen heterogeneidad clínica `baja`, `moderada` o `alta`?

- **GO**: heterogeneidad manejable con subgrupos pre-especificados (suma ≤ "moderada")
- **PIVOT**: alta pero acotable estrechando la población o intervención
- **NO-GO**: extrema, no agregable cuantitativamente

### Criterio 5 — Outcomes comparables

¿Cuántos de los k estudios reportan EL MISMO outcome primario, o uno convertible?

- **GO**: ≥ k=5 con outcome idéntico o convertible (ej. OR ↔ RR con datos crudos)
- **PIVOT**: cada estudio reporta un outcome distinto pero hay proxy razonable
- **NO-GO**: imposible armonizar outcomes sin asumir lo que no se debe

## Output: `06-feasibility.md`

```markdown
---
exploracion: <slug>
fecha_gate: <YYYY-MM-DD>
pregunta_evaluada: "<texto exacto de la pregunta>"
veredicto: GO | PIVOT | NO-GO
veredicto_origen: "peor de los 5 criterios"
---

# Gate de viabilidad — <pregunta corta>

## Pregunta evaluada

**PICO completa**:
- P: ...
- I: ...
- C: ...
- O: ...

## Evaluación criterio por criterio

### 1. k estudios primarios similares — <GO/PIVOT/NO-GO>

- Búsqueda hecha: `<query exacto enviado a biomcp>`
- Resultados: k = <N>
- Filtros aplicados: <años, idioma, diseño>
- Lista DOIs encontrados: (top 10 + count total)
- **Veredicto del criterio**: ...

### 2. SR/MA previo reciente — <GO/PIVOT/NO-GO>

- Búsqueda hecha: ...
- Encontrado: <título + año + DOI o "ninguno">
- Cobertura: ¿exacta, parcial, tangencial?
- **Veredicto del criterio**: ...

### 3. Compatibilidad de diseños — <GO/PIVOT/NO-GO>

- Diseños de los k estudios:
  - RCT: N (%)
  - Cohorte: N (%)
  - ...
- **Veredicto del criterio**: ...

### 4. Heterogeneidad clínica predicha — <GO/PIVOT/NO-GO>

- Ejes relevantes de 02-axes.yaml:
  - <eje>: <baja/moderada/alta>
- Suma cualitativa: ...
- **Veredicto del criterio**: ...

### 5. Outcomes comparables — <GO/PIVOT/NO-GO>

- Outcome primario propuesto: ...
- Estudios que lo reportan: <N>
- Convertibilidad de los demás: ...
- **Veredicto del criterio**: ...

## Veredicto final: <GO | PIVOT | NO-GO>

(El peor de los 5 criterios manda. Si los 5 son GO → GO. Si hay 1+ NO-GO → NO-GO. Si no hay NO-GO pero hay PIVOT → PIVOT.)

## Justificación

(2-3 párrafos: qué arrastra el veredicto, qué sería necesario para subirlo de PIVOT a GO o de NO-GO a PIVOT.)

## Próximos pasos

- Si **GO**: `./scripts/promote.sh <slug-carpeta> meta-<nombre>` desde la raíz del repo.
- Si **PIVOT**: opciones concretas — variante más estrecha / más ancha / cambiar outcome / cambiar comparador. Editar la pregunta y re-correr `/scope-feasibility`.
- Si **NO-GO**: `mv ../<slug-carpeta> ../../archive/` y añadir entrada en `docs/decisions.md` sobre por qué.
```

## Reglas duras

- **No declares GO sin tener los 5 datos.** Si no pudiste evaluar un criterio (ej. MCP caído), el veredicto de ese criterio es PIVOT por defecto, no GO.
- **No suavices el veredicto.** Si el criterio 1 da NO-GO, el veredicto final es NO-GO aunque los otros 4 sean GO. El gate no negocia.
- **No promuevas tú mismo.** Solo evalúas y reportas. `promote.sh` lo corre la usuaria.

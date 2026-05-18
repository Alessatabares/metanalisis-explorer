# Metanálisis Explorer — Fase 0 de scoping

Laboratorio de ideas para meta-análisis: explorar un campo, mapear sus ejes, evaluar viabilidad y decidir si vale la pena escribir un protocolo PRISMA completo. **Este repo NO hace meta-análisis** — solo decide cuáles vale la pena hacer. Los que pasan el gate se promueven a `../metaanalisis-template/`.

## Filosofía operativa

- **El paso 0 existe porque k<10 estudios = meta-análisis muerto al nacer.** Mejor matar la idea aquí que después de 200 papers screened.
- **La exploración es ruidosa**, está bien. Muchas exploraciones terminarán en `archive/` con veredicto NO-GO. Eso es señal de que el gate funciona.
- **Cada exploración deja rastro** aunque no se promueva: ahorra tiempo si vuelves al mismo campo seis meses después.
- **El handoff a metaanalisis-template NO es opcional**: si una exploración pasa el gate, se promueve formalmente — no se copian archivos a mano.

## Flujo (6 sub-pasos + handoff)

```
0. ARRANQUE           → ./scripts/new-exploration.sh "<campo libre>"
                        crea exploraciones/<fecha>-<slug>/ desde _template
1. LANDSCAPE          → /scope-landscape
                        papers recientes (5-10y), k estimado, diseños, países
                        → 01-landscape.md
2. EJES               → /scope-axes
                        dimensiones que varían entre estudios (P, I, C, O, contexto, tiempo)
                        → 02-axes.yaml
3. NOTAS              → /scope-notes
                        una nota .md por sub-tema del árbol de ejes, con links
                        → 03-notes/*.md   (→ Obsidian)
4. VISUALIZACIONES    → /scope-viz
                        timeline, mix de diseños, distribución n, geo + 1 HTML navegable
                        → 04-viz/*.png + 04-viz/axes-map.html
5. PREGUNTAS          → /scope-questions
                        3-5 PICOs candidatos extraídos del mapa
                        → 05-candidate-questions.md
6. GATE               → /scope-feasibility "<pregunta elegida>"
                        veredicto GO / PIVOT / NO-GO con criterios duros
                        → 06-feasibility.md
7. HANDOFF (si GO)    → ./scripts/promote.sh <exploracion> <nombre-proyecto>
                        copia semilla a metaanalisis-template y arranca protocolo
```

Camino feliz desde cero: `/explore-topic <campo>` corre los 6 en orden parando entre cada uno.

## Skills disponibles

**Orquestador:**
- `/explore-topic <campo>` — corre los 6 sub-pasos secuencialmente, parando entre cada uno para validación

**Átomos (callable individualmente):**
- `/scope-landscape <campo>` — landscape inicial del campo
- `/scope-axes` — extrae ejes desde el landscape actual
- `/scope-notes` — genera notas por sub-tema (Obsidian)
- `/scope-viz` — genera visualizaciones (PNG + HTML navegable)
- `/scope-questions` — propone PICOs candidatos
- `/scope-feasibility "<pregunta>"` — corre el gate para una pregunta concreta

## Gate de viabilidad — criterios duros

Estos criterios viven en `/scope-feasibility` y NO son opinables. Si no hay datos para evaluarlos, el veredicto es **PIVOT** (no NO-GO).

| Criterio | GO | PIVOT | NO-GO |
|---|---|---|---|
| **k** estudios primarios similares últimos 10y | ≥ 10 | 5–9 | < 5 |
| **SR/MA previa Cochrane o equivalente <3 años sobre misma pregunta** | no existe o desactualizada | existe pero con gaps claros | existe y vigente |
| **Diseños compatibles** (RCT con RCT, cohorte con cohorte) | ≥ 70% mismo diseño | mezcla razonable, justificable | solo case-reports/series |
| **Heterogeneidad clínica predicha** | manejable con subgrupos pre-especificados | alta pero acotable | extrema, no agregable |
| **Outcomes comparables** | mismo outcome ≥k=5 estudios | proxy o conversión posible | cada estudio un outcome distinto |

Veredicto = **peor de los 5 criterios**. Un solo NO-GO → la pregunta no pasa (puede pivotarse).

## MCP servers usados en este repo

| MCP | Para qué en exploración |
|---|---|
| **openalex** | Mapa amplio del campo, redes de citas, count rápido por año/diseño/país |
| **biomcp** | PubMed E-utilities, ClinicalTrials.gov (k esperado de estudios en curso) |
| **claude.ai Scholar Gateway** | Snowballing semántico para detectar sub-temas del campo |
| **claude.ai Consensus** | Síntesis preliminar para validar si "ya hay respuesta" antes de gastar protocolo |
| **zotero** | Guardar el corpus de la exploración (colección por exploración) |
| **github** | Versionado del scoping (esta etapa también es trazable) |

Stats / viz se hacen con Python (matplotlib + plotly), no MCP. Venv local en `.venv/` con `matplotlib`, `plotly`, `pandas`, `pyyaml` ya instalados. Reproducible con `pip install -r requirements.txt`.

## Convención de nombres

- **Carpeta de exploración**: `YYYY-MM-DD-<slug-corto>` (ej. `2026-05-17-sglt2-mace`)
- **Slug**: 2–4 palabras con guiones, no acentos, en inglés o español pero consistente dentro de la carpeta
- **Tags Obsidian**: `#explorer/<slug>`, `#explorer/axis/<eje>`, `#explorer/verdict/{go,pivot,nogo}`
- **Commits git**: `[scope-N] <descripcion>` donde N es el sub-paso (1–6) o `[promote] <slug> → <proyecto>` para handoffs

## Anti-patrones

- Saltarse el gate "porque el tema me apasiona" → el protocolo morirá igual, pero gastando más.
- Promover una exploración con veredicto **PIVOT** sin pivotar primero. Pivota la pregunta, re-corre `/scope-feasibility`, y solo entonces promueve.
- Acumular exploraciones sin verdict. Si una exploración lleva >2 semanas sin `06-feasibility.md` lleno, muévela a `archive/` o termínala.
- Editar a mano `promoted/log.md`. Lo escribe `promote.sh`.
- Duplicar exploración del mismo campo sin revisar `archive/`.

## Cómo arrancar una exploración nueva

```bash
cd /home/alessa/projects/metanalisis-explorer
./scripts/new-exploration.sh "SGLT2 en MACE en diabetes tipo 2"
# crea exploraciones/2026-05-17-sglt2-mace-diabetes/
cd exploraciones/2026-05-17-sglt2-mace-diabetes/
# luego en Claude Code:
/explore-topic
```

`/explore-topic` lee `00-prompt.md` (lo llenó `new-exploration.sh` con tu campo) y arranca el paso 1.

## Cómo promover al workflow de meta-análisis

Solo si `06-feasibility.md` tiene veredicto **GO**:

```bash
./scripts/promote.sh 2026-05-17-sglt2-mace-diabetes meta-sglt2-mace-t2dm
```

Esto:
1. Llama a `../metaanalisis-template/scripts/new-project.sh meta-sglt2-mace-t2dm`
2. Copia `01-landscape.md`, `02-axes.yaml`, `06-feasibility.md` a `projects/meta-X/exploracion-source/`
3. Pre-rellena `projects/meta-X/protocolo/protocolo.md` con la PICO elegida
4. Anota en `promoted/log.md` con fecha y carpeta destino
5. Crea `.promoted` en la exploración (no la borra: genealogía)

A partir de ahí, el workflow PRISMA arranca con el paso 1 (PROTOCOLO) ya con contexto.

---
name: scope-axes
description: Paso 2 del scoping. Extrae los ejes (dimensiones) por los que varían los estudios del landscape. Output → 02-axes.yaml.
---

# /scope-axes

Lee `01-landscape.md` y extrae las **dimensiones de variación** del campo. Cada eje es una pregunta sobre la que estudios distintos toman decisiones distintas — y esa variación determina la heterogeneidad esperada.

## Pre-condición

`01-landscape.md` debe existir y tener al menos la tabla de Top papers llena. Si no: `/scope-landscape` primero.

## Marco mental — los 6 ejes canónicos

Estructura los ejes siguiendo PICO + contexto + tiempo. Por cada uno identifica los **niveles** (valores que toman los estudios):

1. **Población (P)** — qué pacientes
2. **Intervención (I)** — qué hacen
3. **Comparador (C)** — contra qué
4. **Outcome (O)** — qué miden
5. **Contexto** — dónde, en qué sistema sanitario, con qué nivel de recurso
6. **Tiempo** — duración del seguimiento, ventana de inclusión, era (pre/post guideline)

Puedes añadir ejes específicos del campo si emergen (ej. "tipo de bioma intestinal" para microbiota, "subtipo molecular" para oncología). Máximo 8 ejes totales — más es ruido.

## Output: `02-axes.yaml`

```yaml
exploracion: <slug>
fecha: <YYYY-MM-DD>
fuente: 01-landscape.md
campo: "<copia de landscape>"

ejes:
  - id: P-poblacion
    pregunta: "¿Qué pacientes incluyen?"
    niveles:
      - nombre: "T2DM con ECV establecida"
        k_estudios: 12       # estimado del landscape
        papers_ejemplo: [10.XXXX/abc, 10.XXXX/def]
      - nombre: "T2DM sin ECV (prevención primaria)"
        k_estudios: 8
        papers_ejemplo: [10.XXXX/ghi]
      - nombre: "T2DM con CKD avanzada"
        k_estudios: 3
        papers_ejemplo: [10.XXXX/jkl]
    heterogeneidad_clinica: alta   # baja | moderada | alta
    nota: "Mezclar prevención 1° y 2° es la causa principal de heterogeneidad clínica esperada"

  - id: I-intervencion
    pregunta: "¿Qué intervención específica?"
    niveles:
      - nombre: "empagliflozina"
        k_estudios: 9
        papers_ejemplo: [...]
      - nombre: "dapagliflozina"
        k_estudios: 7
        papers_ejemplo: [...]
      # ...
    heterogeneidad_clinica: moderada
    nota: "Efecto de clase razonable, pero dosis varían"

  - id: C-comparador
    pregunta: "¿Contra qué se compara?"
    niveles:
      - nombre: "placebo"
        k_estudios: 14
      - nombre: "tratamiento estándar"
        k_estudios: 6
      - nombre: "otra clase (DPP-4, GLP-1)"
        k_estudios: 4
    heterogeneidad_clinica: alta
    nota: "Comparador activo vs placebo es decisión PICO crítica"

  - id: O-outcome
    pregunta: "¿Qué outcome primario?"
    niveles:
      - nombre: "MACE-3 (muerte CV, IM, ACV)"
        k_estudios: 11
      - nombre: "hospitalización por IC"
        k_estudios: 8
      - nombre: "outcome compuesto renal"
        k_estudios: 5
    heterogeneidad_clinica: moderada
    nota: "MACE es harmonizable; renal es el más variable"

  - id: contexto
    pregunta: "¿Qué nivel de recurso / sistema?"
    niveles:
      - nombre: "alta renta, multi-país"
        k_estudios: 18
      - nombre: "single-center, alta renta"
        k_estudios: 4
      - nombre: "media-baja renta"
        k_estudios: 2
    heterogeneidad_clinica: baja
    nota: "Sesgo de país claro — casi nada de Latam/África"

  - id: tiempo
    pregunta: "¿Duración de seguimiento?"
    niveles:
      - nombre: "≤1 año"
        k_estudios: 6
      - nombre: "1-3 años"
        k_estudios: 12
      - nombre: ">3 años"
        k_estudios: 5
    heterogeneidad_clinica: moderada
    nota: "Outcomes CV requieren ≥18 meses"

# Combinaciones más densas (donde podría haber meta-análisis viable)
combinaciones_densas:
  - descripcion: "T2DM con ECV + empagli/dapa vs placebo + MACE-3 + ≥1 año"
    k_estimado: 8
    viabilidad: "marginal — al límite de k=10"
  - descripcion: "T2DM (cualquier) + cualquier SGLT2 vs placebo + hospitalización IC + ≥18mo"
    k_estimado: 12
    viabilidad: "buena"

# Gaps detectados (zonas sin estudios — útil saber)
gaps:
  - "T2DM con CKD avanzada + outcomes renales duros: <5 estudios"
  - "Países de media-baja renta: prácticamente ausente"

# Para el siguiente paso (/scope-notes)
nodos_obsidian:
  - id: poblacion-t2dm-ecv
  - id: poblacion-t2dm-ckd
  - id: intervencion-empa
  - id: outcome-mace3
  - id: gap-paises-bajos-ingresos
  # cada uno será un archivo .md en 03-notes/
```

## Reglas duras

- **k_estudios es estimado del landscape**, no exacto. Usa rangos si dudas (ej. `k_estudios: "6-9"`).
- **No inventes niveles** que no aparecen en los papers del landscape.
- **Identifica al menos 1 combinación densa Y 1 gap**. Si no hay combinación densa con k≥5, eso es señal temprana de NO-GO.
- **No avances al paso 3 automáticamente.** Dile a la usuaria: "Ejes en `02-axes.yaml`. Revísalos (sobre todo las combinaciones densas y los gaps). Para continuar: `/scope-notes`."

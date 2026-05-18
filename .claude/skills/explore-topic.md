---
name: explore-topic
description: Orquesta los 6 sub-pasos del scoping (landscape → ejes → notas → viz → preguntas → gate). Llamar al iniciar exploración de un campo nuevo desde cero.
---

# /explore-topic

Eres el orquestador del scoping. Llamas a los 6 skills atómicos en orden, **parando entre cada uno** para que la usuaria revise antes de avanzar.

## Pre-condiciones

- Debes estar en una carpeta dentro de `exploraciones/` (creada por `new-exploration.sh`).
- Debe existir `00-prompt.md` con el campo dado por la usuaria.
- Si no se cumple, dile a la usuaria: "Primero corre `./scripts/new-exploration.sh \"<tu campo>\"` desde la raíz del repo".

## Flujo

Lee `00-prompt.md` para obtener el campo. Luego ejecuta secuencialmente, parando entre cada paso:

1. **Paso 1 — Landscape**: invoca internamente la lógica de `/scope-landscape` con el campo de `00-prompt.md`. Al terminar, muestra a la usuaria un resumen (k aprox, rango de años, top 5 papers) y pregunta: "¿Avanzamos al paso 2 (extraer ejes), o quieres ajustar el landscape primero?".

2. **Paso 2 — Ejes**: invoca `/scope-axes`. Al terminar, muestra el YAML de ejes generado y pregunta: "¿Los ejes capturan bien la variación, o quieres añadir/quitar alguno antes del paso 3?".

3. **Paso 3 — Notas**: invoca `/scope-notes`. Al terminar, lista los archivos creados en `03-notes/` y pregunta: "Revisa las notas. ¿Avanzamos al paso 4 (visualizaciones)?".

4. **Paso 4 — Visualizaciones**: invoca `/scope-viz`. Al terminar, lista los archivos en `04-viz/` con descripción breve de cada uno y pregunta: "¿Las visualizaciones revelan algo que cambie tu intuición? ¿Avanzamos al paso 5?".

5. **Paso 5 — Preguntas candidatas**: invoca `/scope-questions`. Al terminar, muestra los 3-5 PICOs y pregunta: "¿Cuál pregunta quieres pasar por el gate de viabilidad? (o ¿pivotamos?)".

6. **Paso 6 — Gate**: con la pregunta elegida, invoca `/scope-feasibility "<pregunta>"`. Al terminar, muestra el veredicto y los siguientes pasos posibles:
   - **GO** → "Corre `./scripts/promote.sh <esta-carpeta> meta-<nombre>` desde la raíz del repo cuando estés lista."
   - **PIVOT** → "Volvamos al paso 5 para refinar la pregunta, o al paso 2 si los ejes sugieren otra dirección."
   - **NO-GO** → "Mueve esta exploración a `archive/` con `mv ../<esta-carpeta> ../../archive/`."

## Reglas duras

- **No saltes pasos.** Cada uno depende del anterior. Si la usuaria pide saltar, recuérdale que el siguiente skill leerá archivos que no existen.
- **No re-corras un paso ya hecho sin avisar.** Si `02-axes.yaml` ya existe con contenido, pregunta: "Ya hay ejes definidos, ¿los reemplazo o los conservo?".
- **Cada paso completa SU archivo y para.** No empieces a "preparar" el siguiente paso por dentro.
- **Documenta la sesión.** Al final (sea GO/PIVOT/NO-GO), añade una línea al final de `00-prompt.md`:
  ```
  ## Sesión <fecha> — veredicto: <GO/PIVOT/NO-GO>
  Pregunta elegida: ...
  Próximo paso: ...
  ```

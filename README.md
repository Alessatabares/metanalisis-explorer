# metanalisis-explorer

Fase 0 del workflow de meta-análisis: **¿este tema da para un meta-análisis serio?**

Repo de scoping / feasibility que sirve de **antesala** a `metaanalisis-template`. Aquí se exploran campos, se mapean ejes, se proponen preguntas y se aplica un gate de viabilidad. Solo las exploraciones que pasan el gate se promueven al workflow PRISMA completo.

## Por qué existe

Escribir un protocolo PRISMA para un tema con k=3 estudios heterogéneos = meta-análisis muerto al nacer. Mejor descubrirlo en 30 minutos de scoping que tras 2 semanas de screening.

## Flujo en 6 pasos

```
campo libre  →  landscape  →  ejes  →  notas  →  viz  →  preguntas  →  GATE
                                                                       ↓
                                                                  GO / PIVOT / NO-GO
                                                                       ↓
                                                                  (si GO) promote → metaanalisis-template
```

## Empezar

```bash
./scripts/new-exploration.sh "<tu campo de interés>"
cd exploraciones/<carpeta-creada>/
# luego en Claude Code:
/explore-topic
```

Detalle completo en [`CLAUDE.md`](./CLAUDE.md).

## Estructura

```
metanalisis-explorer/
├── CLAUDE.md                # reglas y flujo
├── .claude/skills/          # 7 skills (1 orquestador + 6 átomos)
├── _template/               # esqueleto que se copia al crear exploración
├── exploraciones/           # exploraciones en curso o cerradas
├── promoted/log.md          # registro de las que pasaron a metaanalisis-template
├── archive/                 # exploraciones cerradas con NO-GO (no se borran)
├── scripts/
│   ├── new-exploration.sh
│   └── promote.sh
└── docs/decisions.md        # patrones aprendidos: qué tipos de campo funcionan
```

## Relación con metaanalisis-template

| | metanalisis-explorer | metaanalisis-template |
|---|---|---|
| **Qué hace** | Explora si vale la pena hacer un MA | Ejecuta el MA siguiendo PRISMA 2020 |
| **Estado típico** | Ruidoso, muchos NO-GO en archive | Limpio, solo proyectos vivos |
| **Visibilidad** | Privado (laboratorio) | Público presentable |
| **Trigger de entrada** | Un campo de interés | Una exploración con veredicto GO |
| **Trigger de salida** | `promote.sh` | Manuscrito publicado |

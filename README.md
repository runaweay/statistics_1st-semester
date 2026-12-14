# Métodos Estadísticos en Recursos Naturales (AGP3138)

Laboratorios y trabajo final del curso dictado por el **Prof. Horacio Gilabert** (con David Morales), Facultad de Agronomía y Sistemas Naturales, PUC Chile, 1.er semestre 2026.
Autora: Mariana dos Santos Moreno ([@runaweay](https://github.com/runaweay)). Trabajo final en coautoría con Tomás Guajardo Rodríguez.

> **Resultados, contexto, figuras y conclusiones:** **https://runaweay.github.io/statistics_1st-semester/**
> Este README describe solo el repositorio. Para más información, consulta el HTML.

## Índice

1. [Descripción](#descripción)
2. [Estructura](#estructura)
3. [Datos y validación](#datos-y-validación)
4. [Reproducibilidad](#reproducibilidad)
5. [Uso de IA y créditos](#uso-de-ia-y-créditos)

## Descripción

Cinco laboratorios: regresión lineal, modelos mixtos, GLM, clasificación supervisada y clustering. Más un trabajo final sobre el efecto de cultivos de cobertura en las propiedades físicas del suelo y el rendimiento de maíz (Pirque, AgroUC). En todos, el foco del curso es **validar** los modelos, no solo ajustarlos.

## Estructura

```
├── index.qmd               # documento Quarto: la historia completa (→ docs/)
├── R/
│   ├── 00_setup.R          # paquetes, rutas, tema, funciones
│   ├── 01–05_lab*.R        # un script por laboratorio
│   ├── 06_tf_*.R           # trabajo final: modelos principales
│   ├── 07_tf_*.R           # trabajo final: análisis de sensibilidad
│   └── 99_ejecutar_todo.R
├── data/
│   ├── raw/                # datos crudos, sin modificar (ver data/README.md)
│   └── processed/          # datos listos para modelar
├── outputs/figures|tables  # generados por los scripts
├── img/informes/           # figura de interacción del Lab 1 (del informe entregado)
├── reports/                # informes PDF entregados
├── docs/                   # sitio renderizado (GitHub Pages)
├── references.bib
└── renv.lock
```

`course_material/` (diapositivas, apuntes y artículos) queda solo en la copia local; está en `.gitignore`.

## Datos y validación

Ningún dato es simulado. Los labs usan bases entregadas por el curso; el trabajo final usa mediciones de terreno, que no se publican. Los datos crudos y los procesados están en carpetas separadas. Los scripts validan la estructura de los datos (dimensiones, diseño balanceado, rangos plausibles, `NA` sin imputar) antes de modelar. El detalle por lab está en el HTML.

## Reproducibilidad

```r
renv::restore()
source("R/99_ejecutar_todo.R")
quarto::quarto_render()
```

Los cinco labs se reproducen con los datos del repositorio. Los datos del trabajo final (ensayo de la Fundación AgroUC) no son públicos: el repositorio incluye los scripts y los resultados (`outputs/`), pero no las planillas.

## Uso de IA y créditos

La reorganización del repositorio se hizo con ayuda de Claude (Anthropic); los detalles están en el HTML. Los análisis y las interpretaciones son los de los informes originales. Figuras: © @runaweay; si las usas, cita la fuente. Datos del trabajo final: ensayo de cultivos de cobertura, Estación Experimental de Pirque (Fundación AgroUC).

# Métodos Estadísticos en Recursos Naturales (AGP3138)

Laboratorios y trabajo final del curso impartido por el Prof. Horacio Gilabert, con David Morales, en la Facultad de Agronomía y Sistemas Naturales de la PUC Chile (primer semestre de 2026). Autora Mariana dos Santos Moreno ([@runaweay](https://github.com/runaweay)), con Tomás Guajardo Rodríguez como coautor del trabajo final.

Los resultados, el contexto, las figuras y las conclusiones están en **https://runaweay.github.io/statistics_1st-semester/**, con una pestaña por laboratorio. Este README describe solo el repositorio, así que para más información consulta el HTML.

## Índice

1. [Descripción](#descripción)
2. [Estructura](#estructura)
3. [Datos y validación](#datos-y-validación)
4. [Reproducibilidad](#reproducibilidad)
5. [Uso de IA y créditos](#uso-de-ia-y-créditos)

## Descripción

El repositorio contiene cinco laboratorios (regresión lineal, modelos mixtos, GLM, clasificación supervisada y clustering) y un trabajo final sobre el efecto de los cultivos de cobertura en las propiedades físicas del suelo y el rendimiento del maíz (Pirque, AgroUC). En todos, el foco del curso es validar los modelos y no solo ajustarlos.

## Estructura

```
├── index.qmd               # páginas Quarto con la historia completa (→ docs/)
├── laboratorio_1–5.qmd
├── trabajo_final.qmd
├── R/
│   ├── 00_setup.R          # paquetes, rutas, tema y funciones
│   ├── 01–05_lab*.R        # un script por laboratorio
│   ├── 06_tf_*.R           # trabajo final, modelos principales
│   ├── 07_tf_*.R           # trabajo final, análisis de sensibilidad
│   └── 99_ejecutar_todo.R
├── data/
│   ├── raw/                # datos crudos sin modificar (ver data/README.md)
│   └── processed/          # datos listos para modelar
├── outputs/figures|tables  # generados por los scripts
├── img/informes/           # figura de interacción del Laboratorio 1 (del informe entregado)
├── reports/                # informes PDF entregados
├── docs/                   # sitio renderizado (GitHub Pages)
├── references.bib
└── renv.lock
```

`course_material/` (diapositivas, apuntes y artículos) queda solo en la copia local, pues está en `.gitignore`.

## Datos y validación

Ningún dato es simulado. Los laboratorios usan bases entregadas por el curso y el trabajo final usa mediciones de terreno, que no se publican. Los datos crudos y los procesados están en carpetas separadas, y los scripts validan la estructura de los datos (dimensiones, diseño balanceado, rangos plausibles y `NA` sin imputar) antes de modelar. El detalle de cada laboratorio está en el HTML.

## Reproducibilidad

```r
renv::restore()
source("R/99_ejecutar_todo.R")
quarto::quarto_render()
```

Los cinco laboratorios se reproducen con los datos del repositorio. Los datos del trabajo final (ensayo de la Fundación AgroUC) no son públicos, por lo que el repositorio incluye los scripts y los resultados (`outputs/`), pero no las planillas.

## Uso de IA y créditos

La reorganización del repositorio se hizo con ayuda de Claude (Anthropic), y los detalles están en el HTML. Los análisis y las interpretaciones son los de los informes originales. Las figuras son de @runaweay, así que si las usas, cita la fuente. Los datos del trabajo final vienen del ensayo de cultivos de cobertura de la Estación Experimental de Pirque (Fundación AgroUC).

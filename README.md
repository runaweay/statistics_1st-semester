# Métodos Estadísticos en Recursos Naturales (AGP3138) - Laboratorios y trabajo final

**Autora:** Mariana dos Santos Moreno (@runaweay); **Profesor:** Prof. Horacio Gilabert, con David Morales; **Coautor del trabajo final:** Tomás Guajardo Rodríguez

Cinco laboratorios y el trabajo final del curso AGP3138 Métodos Estadísticos en Recursos Naturales (Facultad de Agronomía y Sistemas Naturales, PUC Chile, 1.er semestre 2026). Lo cursé al inicio del doctorado y aquí lo reorganicé como proyecto reproducible.

⚠️ **Los datos, los informes y el material del curso no están en este repositorio**, pues los datos fueron entregados por el profesor o pertenecen al ensayo de la Fundación AgroUC. Aquí están solo el código, las tablas de resultados y las figuras que elaboré. ⚠️

> Para ver los resultados, ir al sitio <https://runaweay.github.io/statistics_1st-semester/>.
> Allí están el contexto, los métodos, las figuras, las conclusiones y las referencias de cada laboratorio.

## 📂 Contenido

- [Preguntas](#-preguntas)
- [Estructura del repositorio](#-estructura-del-repositorio)
- [Validación de los datos](#-validación-de-los-datos)
- [Reproducibilidad](#-reproducibilidad)
- [Uso de inteligencia artificial](#-uso-de-inteligencia-artificial)
- [Créditos](#-créditos)

## ❓ Preguntas

1. **Laboratorio 1** - Qué variables explican el precio de una vivienda en Boston?
2. **Laboratorio 2** - Incorporar la jerarquía de un inventario forestal mejora el modelo entre diámetro y altura?
3. **Laboratorio 3** - Qué variables predicen la presencia de un hongo en celdas espaciales?
4. **Laboratorio 4** - Qué clasifica mejor la diabetes, una regresión logística o un Random Forest?
5. **Laboratorio 5** - Existen grupos naturales entre 178 vinos, y son consistentes entre métodos?
6. **Trabajo final** - Cómo afectan dos cultivos de cobertura a las propiedades físicas del suelo y al rendimiento del maíz?

## 📁 Estructura del repositorio

```
statistics_1st-semester/
├── index.qmd, _quarto.yml           #sitio del curso (Quarto)
├── laboratorio_1.qmd a _5.qmd       #una página por laboratorio
├── trabajo_final.qmd
├── R/
│   ├── 00_setup.R                   #paquetes, rutas, tema y funciones
│   ├── 01_lab1 a 05_lab5_*.R        #un script por laboratorio
│   ├── 06_tf_*.R, 07_tf_*.R         #trabajo final y análisis de sensibilidad
│   ├── 99_ejecutar_todo.R
│   └── quarto_helpers.R             #funciones que usan las páginas
├── data/                            #datos (no incluidos), raw/ crudos y processed/ procesados
├── outputs/figures/, outputs/tables/ #generados por los scripts
├── img/informes/                    #figura de interacción del laboratorio 1
├── assets/                          #estilo APA y CSS del sitio
├── docs/                            #sitio generado (GitHub Pages)
├── references.bib
└── renv/, renv.lock                 #versiones de los paquetes
```

## ✅ Validación de los datos

Los datos crudos (`data/raw/`) no se modifican, y todo procesamiento queda en `data/processed/`. Antes de modelar, los scripts revisan la estructura de los datos, por ejemplo el número de rodales del laboratorio 2 y, en el trabajo final, las dimensiones, el diseño balanceado, los rangos físicamente posibles y los `NA` sin imputar. El detalle de cada archivo está en `data/README.md`.

## 🔁 Reproducibilidad

Desarrollado con R 4.3.3 y Quarto. Las versiones de los paquetes están en `renv.lock`, y las rutas usan `here()`, sin `setwd()` ni rutas absolutas.

1. Clonar el repositorio y abrir `statistics_1st-semester.Rproj` en RStudio.
2. Pedir los datos al profesor del curso y guardarlos en `data/raw/` con los nombres de `data/README.md`. Los datos del trabajo final no son públicos.
3. Instalar los paquetes con las mismas versiones con `renv::restore()`.
4. Ejecutar `source("R/99_ejecutar_todo.R")`, que corre los scripts y regenera `outputs/`.
5. En la Terminal, desde la carpeta raíz, ejecutar `quarto render` para actualizar el sitio en `docs/`.

## 👾 Uso de inteligencia artificial

Usé Claude (Anthropic) para reorganizar este repositorio en diciembre de 2026 y verificar que los cinco laboratorios y el trabajo final reprodujeran los resultados entregados. Los análisis, las decisiones metodológicas y las interpretaciones son los de los informes originales, hechos por mí (y con Tomás Guajardo en el trabajo final). Revisé el contenido final.

## 🙌 Créditos

- Prof. Horacio Gilabert y David Morales, por el curso AGP3138 y los datos de los laboratorios.
- Tomás Guajardo Rodríguez, coautor del trabajo final, con datos del ensayo de cultivos de cobertura de la Estación Experimental de Pirque (Fundación AgroUC), entregados por la Prof. Dr. Leah R.
- Prof. Sara Acevedo, por las buenas prácticas de organización del curso Visualización de datos medioambientales con R.
- Paquetes de R tidyverse, lme4, lmerTest, nlme, emmeans, car, caret, randomForest, pROC, cluster, FactoMineR, factoextra y renv; sitio hecho con Quarto.
- Figuras de elaboración propia (@runaweay). Si las usa, por favor cite este repositorio.

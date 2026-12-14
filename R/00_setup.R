# =============================================================================
# 00_setup.R - paquetes, rutas, tema y funciones comunes
# Proyecto: Métodos Estadísticos en Recursos Naturales (AGP3138), PUC Chile
# Autora: Mariana dos Santos Moreno (@runaweay)
# =============================================================================
# Se carga al inicio de cada script con: source(here::here("R", "00_setup.R"))
# Los paquetes quedan registrados en renv.lock (restaurar con renv::restore()).

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(readxl)
})

set.seed(123) # semilla usada en todos los laboratorios

# --- Rutas -------------------------------------------------------------------
dir_raw  <- here("data", "raw")
dir_proc <- here("data", "processed")
dir_fig  <- here("outputs", "figures")
dir_tab  <- here("outputs", "tables")

# --- Créditos en las figuras -------------------------------------------------
# El caption no repite lo que ya muestra la figura: lleva la autoría.
credito    <- "@runaweay"
credito_tf <- "@runaweay & Tomás Guajardo R."

# --- Tema y paletas ----------------------------------------------------------
tema_mern <- theme_bw(base_size = 11) +
  theme(
    panel.grid       = element_blank(),
    axis.text        = element_text(color = "black"),
    strip.background = element_rect(fill = "white", colour = "black"),
    plot.caption     = element_text(color = "grey40", size = 8, hjust = 1),
    legend.title     = element_blank()
  )
theme_set(tema_mern)

cores_cobertura <- c(Avena = "#E69F00", Barbecho = "#999999", Multiespecie = "#009E73")

# --- Guardar figuras ---------------------------------------------------------
# guardar_fig(p, "lab02", "aic") -> outputs/figures/lab02/aic.png
guardar_fig <- function(plot, carpeta, nombre, width = 7, height = 4.5, dpi = 300) {
  ruta <- file.path(dir_fig, carpeta)
  dir.create(ruta, recursive = TRUE, showWarnings = FALSE)
  ggsave(file.path(ruta, paste0(nombre, ".png")), plot,
         width = width, height = height, dpi = dpi, bg = "white")
  invisible(plot)
}

# Para gráficos de R base (corrplot, plot.lm, dendrogramas):
# png_base("lab01", "diagnostico", { plot(modelo) })
png_base <- function(carpeta, nombre, expr, width = 7, height = 5, res = 300) {
  ruta <- file.path(dir_fig, carpeta)
  dir.create(ruta, recursive = TRUE, showWarnings = FALSE)
  png(file.path(ruta, paste0(nombre, ".png")), width = width, height = height,
      units = "in", res = res)
  on.exit(dev.off())
  force(expr)
  mtext(credito, side = 1, line = -1, adj = 1, outer = TRUE, cex = 0.6, col = "grey40")
}

guardar_tab <- function(df, nombre) {
  dir.create(dir_tab, recursive = TRUE, showWarnings = FALSE)
  write_csv(df, file.path(dir_tab, paste0(nombre, ".csv")))
  invisible(df)
}

# Avisa si falta un archivo crudo (los datos de los laboratorios los entregó el curso
# y deben estar en data/raw/<laboratorio>/ antes de correr el script).
leer_crudo <- function(lab, archivo, ...) {
  ruta <- file.path(dir_raw, lab, archivo)
  if (!file.exists(ruta)) {
    stop("Falta ", ruta, ". Copia el archivo entregado en el curso a esa carpeta.",
         call. = FALSE)
  }
  if (grepl("\\.csv$", archivo)) {
    sep <- if (grepl(";", readLines(ruta, n = 1))) ";" else ","
    read_delim(ruta, delim = sep, show_col_types = FALSE, ...)
  }
  else read_excel(ruta, ...)
}

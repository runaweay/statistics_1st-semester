# =============================================================================
# Laboratorio 2 - Modelos mixtos: relación DAP–altura en un inventario forestal
# Datos: arbolesInventario.xlsx (crudo, entregado en el curso) ->
#        30 rodales con ≥ 5 parcelas (data/processed/lab02_modelos_mixtos/)
# Modelo base: log(h) = β0 + β1 × 1/√d   (h = altura [m], d = DAP [cm])
# =============================================================================

source(here::here("R", "00_setup.R"))
library(lme4)
library(lmerTest)
library(nlme)

lab       <- "lab02_modelos_mixtos"
ruta_proc <- file.path(dir_proc, lab, "datos_30_rodales.xlsx")

# --- 1. Datos: selección de 30 rodales (crudo -> procesado) -------------------
if (file.exists(file.path(dir_raw, lab, "arbolesInventario.xlsx"))) {
  crudo <- leer_crudo(lab, "arbolesInventario.xlsx")
  validos <- crudo |>
    group_by(rodal) |>
    summarise(n_parcelas = n_distinct(parcela)) |>
    filter(n_parcelas >= 5)
  set.seed(123)
  rodales_sel <- sample(validos$rodal, 30)
  sel <- filter(crudo, rodal %in% rodales_sel)
} else {
  sel <- read_excel(ruta_proc) # misma selección, guardada en el semestre
}

datos <- sel |>
  mutate(
    log_h      = log(altura),
    inv_sqrt_d = 1 / sqrt(dap),
    rodal      = factor(rodal),
    parcela    = factor(parcela)
  )
stopifnot(n_distinct(datos$rodal) == 30)

# --- 2. Nueve estructuras de efectos aleatorios -------------------------------
f <- log_h ~ inv_sqrt_d
modelos <- list(
  a = lm(f, data = datos),
  b = lmer(update(f, . ~ . + (1 | rodal)), data = datos),
  c = lmer(update(f, . ~ . + (0 + inv_sqrt_d | rodal)), data = datos),
  d = lmer(update(f, . ~ . + (1 + inv_sqrt_d | rodal)), data = datos),
  e = lmer(update(f, . ~ . + (1 | parcela)), data = datos),
  f = lmer(update(f, . ~ . + (0 + inv_sqrt_d | parcela)), data = datos),
  g = lmer(update(f, . ~ . + (1 + inv_sqrt_d | parcela)), data = datos),
  h = lmer(update(f, . ~ . + (1 | rodal) + (0 + inv_sqrt_d | parcela)), data = datos),
  i = lmer(update(f, . ~ . + (1 | parcela) + (0 + inv_sqrt_d | rodal)), data = datos)
)

tabla_aic <- tibble(
  modelo = names(modelos),
  AIC    = map_dbl(modelos, AIC),
  b0     = map_dbl(modelos, ~ if (inherits(.x, "lm")) coef(.x)[1] else fixef(.x)[1]),
  b1     = map_dbl(modelos, ~ if (inherits(.x, "lm")) coef(.x)[2] else fixef(.x)[2])
) |> arrange(AIC)
guardar_tab(tabla_aic, "lab02_aic_modelos")

# --- 3. Bonus: correlación de simetría compuesta (nlme) -----------------------
m_bonus <- lme(f, random = ~ 1 | rodal / parcela,
               correlation = corCompSymm(form = ~ 1 | rodal / parcela),
               data = datos, method = "ML")
m_h_ml <- update(modelos$h, REML = FALSE)
AIC(m_h_ml, m_bonus)

# --- 4. Figuras --------------------------------------------------------------
p1 <- ggplot(datos, aes(dap, altura)) +
  geom_point(alpha = .2, size = .8) +
  labs(x = "DAP (cm)", y = "Altura (m)", caption = credito)
guardar_fig(p1, "lab02", "dap_vs_altura", 6, 4)

set.seed(123)
rod6 <- sample(levels(datos$rodal), 6)
p2 <- ggplot(filter(datos, rodal %in% rod6), aes(inv_sqrt_d, log_h, colour = rodal)) +
  geom_point(alpha = .3, size = .8) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_colour_brewer(palette = "Dark2") +
  labs(x = expression(1 / sqrt(DAP)), y = "log(altura)", colour = "Rodal",
       caption = credito) +
  theme(legend.title = element_text())
guardar_fig(p2, "lab02", "variabilidad_rodales", 6, 4)

p3 <- ggplot(tabla_aic, aes(reorder(modelo, -AIC), AIC)) +
  geom_col(fill = "grey60") + coord_flip() +
  labs(x = "Modelo", y = "AIC", caption = credito)
guardar_fig(p3, "lab02", "comparacion_aic", 5, 4)

png_base("lab02", "diagnostico_modelo_h", {
  par(mfrow = c(1, 2))
  qqnorm(resid(modelos$h), main = ""); qqline(resid(modelos$h))
  plot(fitted(modelos$h), resid(modelos$h), xlab = "Ajustados", ylab = "Residuos")
  abline(h = 0, lty = 2)
}, 8, 4)

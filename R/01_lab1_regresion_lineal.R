# =============================================================================
# Laboratorio 1 - Regresión lineal múltiple y diagnósticos
# Datos: boston.csv (506 viviendas, 14 variables), entregado en el curso
# Pregunta: ¿qué variables explican el precio de la vivienda (Price)?
# =============================================================================
# Nota: en el semestre este lab se hizo en la consola; este script reconstruye
# el flujo a partir de las salidas guardadas en el informe (reports/lab01_*.pdf).

source(here::here("R", "00_setup.R"))
library(car)    # ncvTest, durbinWatsonTest, vif, outlierTest
library(GGally)

lab   <- "lab01_regresion_lineal"
datos <- leer_crudo(lab, "boston.csv")

# --- 1. Exploración ----------------------------------------------------------
cor_price <- cor(datos$Price, select(datos, -Price)) # RM ≈ 0.69; LSTAT ≈ -0.74
p_disp <- ggpairs(select(datos, Price, RM, LSTAT, NOX, TAX)) + labs(caption = credito)
guardar_fig(p_disp, "lab01", "matriz_dispersion", 8, 8)

for (v in c("RM", "LSTAT")) {
  p <- ggplot(datos, aes(.data[[v]], Price)) +
    geom_point(alpha = .5) + geom_smooth(method = "lm", se = FALSE, colour = "black") +
    labs(caption = credito)
  guardar_fig(p, "lab01", paste0(tolower(v), "_vs_price"), 5, 4)
}

# Variable categórica: CHAS (vivienda junto al río Charles)
datos$CHAS <- factor(datos$CHAS)
summary(aov(Price ~ CHAS, data = datos))

# --- 2. Modelos --------------------------------------------------------------
lm1 <- lm(Price ~ RM + LSTAT, data = datos)
lm2 <- lm(Price ~ RM + LSTAT + NOX + TAX, data = datos)
lm3 <- lm(Price ~ RM + LSTAT + RM:LSTAT, data = datos)

comparacion <- tibble(
  modelo = c("lm1", "lm2", "lm3"),
  r2     = map_dbl(list(lm1, lm2, lm3), ~ summary(.x)$r.squared),
  r2_adj = map_dbl(list(lm1, lm2, lm3), ~ summary(.x)$adj.r.squared),
  AIC    = AIC(lm1, lm2, lm3)$AIC,
  BIC    = BIC(lm1, lm2, lm3)$BIC
)
guardar_tab(comparacion, "lab01_comparacion_modelos")
anova(lm1, lm2, lm3)
anova(lm1, update(lm1, . ~ . + CHAS)) # efecto de CHAS (no se incluyó en el final)

# --- 3. Validación del modelo final (lm3) -------------------------------------
png_base("lab01", "diagnostico_lm3", { par(mfrow = c(2, 2)); plot(lm3) }, 8, 7)
ncvTest(lm3)               # homocedasticidad
shapiro.test(resid(lm3))   # normalidad
durbinWatsonTest(lm3)      # autocorrelación
vif(lm3, type = "predictor")
outlierTest(lm3)

# Métricas de error
res <- resid(lm3)
metricas <- tibble(B = mean(res), ECM = mean(res^2), MAD = mean(abs(res)))
guardar_tab(metricas, "lab01_metricas_error")

p_ajuste <- ggplot(tibble(obs = datos$Price, aj = fitted(lm3)), aes(aj, obs)) +
  geom_point(alpha = .5) + geom_abline(linetype = 2) +
  labs(x = "Precio ajustado", y = "Precio observado", caption = credito)
guardar_fig(p_ajuste, "lab01", "observado_vs_ajustado", 5, 4.5)

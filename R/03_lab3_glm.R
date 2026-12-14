# =============================================================================
# Laboratorio 3 - Modelos lineales generalizados (GLM binomial)
# Datos: Dataset2_500x500.xlsx (celdas espaciales; entregado en el curso)
# Pregunta: ¿qué variables predicen la presencia del hongo Cordyceps castedini?
# Respuesta: Y1 = 1 si MPB (n.º de árboles infectados) > 0
# =============================================================================

source(here::here("R", "00_setup.R"))
library(caret)
library(pROC)
library(GGally)

lab   <- "lab03_glm"
datos <- leer_crudo(lab, "Dataset2_500x500.xlsx") |>
  mutate(Y1 = as.integer(MPB > 0),
         estado = factor(Y1, levels = 0:1, labels = c("No infectado", "Infectado")))

cores_inf <- c("No infectado" = "darkseagreen4", "Infectado" = "lightpink3")
preds <- c("Highest_TMax_C", "RelativeHumidity_perc", "PineCover", "BP1")

# --- 1. Exploración ----------------------------------------------------------
violin <- function(v, ylab) {
  ggplot(datos, aes(estado, .data[[v]], fill = estado)) +
    geom_violin(trim = FALSE) + geom_boxplot(width = .05, fill = "white") +
    scale_fill_manual(values = cores_inf) +
    labs(x = NULL, y = ylab, caption = credito) + theme(legend.position = "none")
}
guardar_fig(violin("PineCover", "Cobertura de pinos (%)"), "lab03", "pinecover", 5, 4)
guardar_fig(violin("Highest_TMax_C", "Temperatura máxima anual (°C)"), "lab03", "tmax", 5, 4)
guardar_fig(violin("RelativeHumidity_perc", "Humedad relativa (%)"), "lab03", "humedad", 5, 4)
guardar_fig(ggplot(datos, aes(MPB)) + geom_histogram(bins = 30, fill = "grey70", colour = "black") +
              labs(x = "Árboles infectados (MPB)", y = "Frecuencia", caption = credito),
            "lab03", "histograma_mpb", 5, 4)
guardar_fig(ggpairs(datos, columns = preds, aes(colour = estado, alpha = .5)) +
              scale_colour_manual(values = cores_inf) + scale_fill_manual(values = cores_inf) +
              labs(caption = credito), "lab03", "correlograma", 8, 8)

# --- 2. Modelo completo vs. reducido ------------------------------------------
m_full  <- glm(Y1 ~ Highest_TMax_C + RelativeHumidity_perc + PineCover + BP1,
               data = datos, family = binomial)
m_final <- update(m_full, . ~ . - RelativeHumidity_perc) # humedad n.s. (p = 0.32)
AIC(m_full, m_final)
exp(coef(m_final))                               # odds ratios
deviance(m_final) / df.residual(m_final)          # sobredispersión (< 1: no hay)

# --- 3. Validación: 70 % entrenamiento / 30 % prueba ---------------------------
set.seed(123)
id_train <- sample(seq_len(nrow(datos)), 0.7 * nrow(datos))
train <- datos[id_train, ]
test  <- datos[-id_train, ]

m_val <- update(m_final, data = train)
prob  <- predict(m_val, newdata = test, type = "response")
pred  <- factor(as.integer(prob > 0.5), levels = 0:1)
cm    <- confusionMatrix(pred, factor(test$Y1, levels = 0:1), positive = "1")
cm    # accuracy, kappa, sensibilidad, especificidad

roc_obj <- roc(test$Y1, prob)
p_roc <- ggroc(roc_obj, colour = "darkseagreen4", linewidth = 1.1, legacy.axes = TRUE) +
  geom_abline(linetype = 2, colour = "grey60") +
  annotate("text", x = .7, y = .2, label = sprintf("AUC = %.3f", auc(roc_obj))) +
  labs(x = "1 - Especificidad", y = "Sensibilidad", caption = credito)
guardar_fig(p_roc, "lab03", "curva_roc", 5, 4.5)

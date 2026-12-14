# =============================================================================
# Laboratorio 4 - Aprendizaje supervisado: regresión logística vs. Random Forest
# Datos: diabetes.xlsx (768 mujeres Pima, Arizona; entregado en el curso)
# Pregunta: ¿qué método clasifica mejor diabéticas / no diabéticas?
# =============================================================================

source(here::here("R", "00_setup.R"))
library(caret)
library(randomForest)
library(pROC)
library(car)
library(corrplot)

lab      <- "lab04_clasificacion"
diabetes <- leer_crudo(lab, "diabetes.xlsx")

# Ceros fisiológicamente imposibles (GLUC, DBP, TRIC, INSUL, BMI): siguiendo la
# pauta del lab se mantuvieron los valores originales (sin imputación).
IMPUTAR_CEROS <- FALSE
if (IMPUTAR_CEROS) {
  for (v in c("GLUC", "DBP", "TRIC", "INSUL", "BMI")) {
    x <- replace(diabetes[[v]], diabetes[[v]] == 0, NA)
    diabetes[[v]] <- replace(x, is.na(x), median(x, na.rm = TRUE))
  }
}
diabetes$DIAB <- factor(diabetes$DIAB, levels = 0:1, labels = c("No", "Yes"))

# --- 1. Exploración ----------------------------------------------------------
cores_diab <- c(No = "lightpink1", Yes = "darkseagreen3")
caja <- function(v, ylab) {
  ggplot(diabetes, aes(DIAB, .data[[v]], fill = DIAB)) + geom_boxplot() +
    scale_fill_manual(values = cores_diab) +
    scale_x_discrete(labels = c("No diabética", "Diabética")) +
    labs(x = NULL, y = ylab, caption = credito) + theme(legend.position = "none")
}
guardar_fig(caja("GLUC", "Glucosa plasmática (mg/dL)"), "lab04", "glucosa", 4.5, 4)
guardar_fig(caja("BMI", "IMC (kg m⁻²)"), "lab04", "imc", 4.5, 4)
guardar_fig(caja("EDAD", "Edad (años)"), "lab04", "edad", 4.5, 4)
png_base("lab04", "correlaciones", {
  corrplot(cor(select(diabetes, -DIAB)), method = "color", type = "upper", order = "hclust",
           addCoef.col = "black", number.cex = .7, tl.col = "black", tl.srt = 45, diag = FALSE)
}, 6, 6)

# --- 2. Partición 70/30 estratificada -----------------------------------------
set.seed(123)
id_train <- createDataPartition(diabetes$DIAB, p = 0.70, list = FALSE)
train <- diabetes[id_train, ]
test  <- diabetes[-id_train, ]

# --- 3. Regresión logística ---------------------------------------------------
m_log <- glm(DIAB ~ ., data = train, family = binomial)
vif(m_log)                                          # todos < 2
or <- exp(cbind(OR = coef(m_log), confint(m_log)))
prob_log <- predict(m_log, newdata = test, type = "response")
pred_log <- factor(ifelse(prob_log > 0.5, "Yes", "No"), levels = c("No", "Yes"))
cm_log   <- confusionMatrix(pred_log, test$DIAB)

# --- 4. Random Forest (500 árboles) --------------------------------------------
set.seed(123)
m_rf    <- randomForest(DIAB ~ ., data = train, ntree = 500, importance = TRUE)
pred_rf <- predict(m_rf, newdata = test)
prob_rf <- predict(m_rf, newdata = test, type = "prob")[, "Yes"]
cm_rf   <- confusionMatrix(pred_rf, test$DIAB)

imp <- tibble(variable = rownames(importance(m_rf)),
              gini = importance(m_rf)[, "MeanDecreaseGini"])
p_imp <- ggplot(imp, aes(reorder(variable, gini), gini)) +
  geom_col(fill = "#2C7FB8") + coord_flip() +
  labs(x = NULL, y = "Mean Decrease Gini", caption = credito)
guardar_fig(p_imp, "lab04", "importancia_rf", 5, 4)

# --- 5. Validación: comparación en la muestra de prueba -------------------------
roc_log <- roc(test$DIAB, prob_log)
roc_rf  <- roc(test$DIAB, prob_rf)
resultados <- tibble(
  modelo      = c("Regresión logística", "Random Forest"),
  accuracy    = c(cm_log$overall["Accuracy"], cm_rf$overall["Accuracy"]),
  sensitivity = c(cm_log$byClass["Sensitivity"], cm_rf$byClass["Sensitivity"]),
  specificity = c(cm_log$byClass["Specificity"], cm_rf$byClass["Specificity"]),
  AUC         = c(auc(roc_log), auc(roc_rf))
)
guardar_tab(resultados, "lab04_comparacion_modelos")

p_roc <- ggroc(list(`Logística` = roc_log, `Random Forest` = roc_rf), legacy.axes = TRUE) +
  geom_abline(linetype = 2, colour = "grey60") +
  scale_colour_manual(values = c("blue", "red")) +
  labs(x = "1 - Especificidad", y = "Sensibilidad", caption = credito)
guardar_fig(p_roc, "lab04", "curvas_roc", 5.5, 4.5)

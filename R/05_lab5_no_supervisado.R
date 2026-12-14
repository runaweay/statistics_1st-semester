# =============================================================================
# Laboratorio 5 - Aprendizaje no supervisado: clustering de vinos
# Datos: vinos.xlsx (178 muestras, 13 variables químicas; entregado en el curso)
# Pregunta: ¿existen grupos naturales entre las muestras? ¿son consistentes?
# =============================================================================

source(here::here("R", "00_setup.R"))
library(cluster)
library(factoextra)
library(FactoMineR)
library(corrplot)
library(randomForest)
library(rpart)
library(caret)

lab  <- "lab05_no_supervisado"
wine <- leer_crudo(lab, "vinos.xlsx")
cores_vinho <- c("#7B1E3A", "#C06C84", "#E6B8C4")

# --- 1. Exploración y estandarización (Z-score) --------------------------------
png_base("lab05", "boxplots", {
  par(mfrow = c(3, 5), mar = c(3, 3, 2, 1))
  for (v in names(wine)) boxplot(wine[[v]], main = v, col = "#E6B8C4", border = "#4A0E1A")
}, 10, 6)
png_base("lab05", "correlaciones", {
  corrplot(cor(wine), method = "color", type = "upper", addCoef.col = "black",
           number.cex = .6, tl.col = "black", tl.srt = 45, diag = FALSE,
           col = colorRampPalette(c("#4A0E1A", "white", "#8B1E3F"))(200))
}, 7, 7)
wine_z <- scale(wine)

# --- 2. Clustering jerárquico (Ward.D2, distancia euclidiana) -------------------
hc <- hclust(dist(wine_z), method = "ward.D2")
png_base("lab05", "dendrograma", {
  plot(hc, labels = FALSE, hang = -1, main = "", xlab = "Muestras de vino", sub = "")
  rect.hclust(hc, k = 3, border = cores_vinho)
}, 8, 5)
grupo_h <- factor(cutree(hc, k = 3))

# --- 3. Número de grupos: codo y silhouette -------------------------------------
set.seed(123)
k_eval <- tibble(k = 1:10) |>
  mutate(
    wss = map_dbl(k, ~ kmeans(wine_z, .x, nstart = 50)$tot.withinss),
    sil = map_dbl(k, ~ if (.x == 1) NA else
      mean(silhouette(kmeans(wine_z, .x, nstart = 50)$cluster, dist(wine_z))[, 3]))
  )
guardar_tab(k_eval, "lab05_codo_silhouette")

# --- 4. K-means final (k = 3) y comparación con Ward ---------------------------
set.seed(123)
km <- kmeans(wine_z, centers = 3, nstart = 50)
grupo_km <- factor(km$cluster)
table(Ward = grupo_h, Kmeans = grupo_km)
perfil <- wine |> mutate(grupo = grupo_h) |> group_by(grupo) |> summarise(across(everything(), mean))
guardar_tab(perfil, "lab05_perfil_grupos_ward")

p_pca <- fviz_pca_ind(PCA(wine_z, graph = FALSE), habillage = grupo_km, palette = cores_vinho,
                      geom = "point", addEllipses = TRUE, ellipse.alpha = .1,
                      legend.title = "Cluster", title = NULL) +
  labs(title = NULL, caption = credito) + tema_mern + theme(legend.title = element_text())
guardar_fig(p_pca, "lab05", "pca_kmeans", 6, 5)

# --- 5. Validación de los grupos con Random Forest (70/30) ----------------------
dados_rf <- as_tibble(wine) |> mutate(grupo_h = grupo_h)
set.seed(123)
id_train <- createDataPartition(dados_rf$grupo_h, p = 0.7, list = FALSE)
rf <- randomForest(grupo_h ~ ., data = dados_rf[id_train, ], importance = TRUE)
pred <- predict(rf, newdata = dados_rf[-id_train, ])
confusionMatrix(pred, dados_rf$grupo_h[-id_train])

imp <- tibble(variable = rownames(importance(rf)),
              mda = importance(rf)[, "MeanDecreaseAccuracy"])
p_imp <- ggplot(imp, aes(reorder(variable, mda), mda)) +
  geom_col(fill = "#C06C84") + coord_flip() +
  labs(x = NULL, y = "Mean Decrease Accuracy", caption = credito)
guardar_fig(p_imp, "lab05", "importancia_rf", 5, 4.5)

# Árbol de decisión (complemento interpretativo)
arbol <- rpart(grupo_h ~ ., data = dados_rf, method = "class")
png_base("lab05", "arbol_decision", { plot(arbol, margin = .1); text(arbol, use.n = TRUE, cex = .7) }, 7, 5)

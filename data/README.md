# Datos

Los datos no se publican en el repositorio. Los de los laboratorios fueron entregados por el profesor del curso, y los del trabajo final pertenecen al ensayo de la Fundación AgroUC. Para reproducir los análisis, guardarlos con estos nombres.

| Carpeta | Contenido |
|---|---|
| `raw/lab01_regresion_lineal/` | `boston.csv` (separador `;`) |
| `raw/lab02_modelos_mixtos/` | `arbolesInventario.xlsx` |
| `raw/lab03_glm/` | `Dataset2_500x500.xlsx` |
| `raw/lab04_clasificacion/` | `diabetes.xlsx` |
| `raw/lab05_no_supervisado/` | `vinos.xlsx`, recuperado del ambiente de R del semestre (`environmentlab5.RData`), con las mismas 178 muestras y 13 variables |
| `raw/trabajo_final/` | planillas de campo y laboratorio (agregados, compactación, densidad aparente, peso fresco, infiltrómetro) y la planilla consolidada del equipo |
| `processed/lab02_modelos_mixtos/datos_30_rodales.xlsx` | 30 rodales seleccionados (`set.seed(123)`) |
| `processed/trabajo_final/datos_promediados.xlsx` | un valor por parcela y temporada (hojas `OTONO_FINAL` y `VERANO_FINAL`) |
| `processed/trabajo_final/datos_sin_promediar.xlsx` | observaciones originales, para el análisis de sensibilidad |
| `processed/trabajo_final/datos_mern_parcela.csv` | versión ancha (una fila por parcela) |

Los datos crudos no se modifican, y todo procesamiento queda en `processed/`.

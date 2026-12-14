# Corre todos los scripts en orden. Los laboratorios cuyos datos crudos no están en
# data/raw/ se omiten con un aviso (ver README).
scripts <- list.files(here::here("R"), pattern = "^0[1-7]_.*\\.R$", full.names = TRUE)
for (s in scripts) {
  message("▶ ", basename(s))
  tryCatch(source(s, local = new.env()),
           error = function(e) message("  omitido: ", conditionMessage(e)))
}

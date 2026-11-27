# Ejemplo del ciclo completo: registrar antes del partido, cerrar después y medir.
# Usa equipos inventados y un archivo temporal.
source("R/metricas.R"); source("R/bitacora.R")
archivo <- tempfile(fileext = ".csv")
antes <- como_utc("2030-01-01 12:00"); despues <- como_utc("2030-01-03 12:00")
registrar_pronostico(archivo, 1, "2030-01-02 20:00", "Equipo A", "Equipo B", c(0.50, 0.30, 0.20), antes)
registrar_pronostico(archivo, 2, "2030-01-02 22:00", "Equipo C", "Equipo D", c(0.25, 0.25, 0.50), antes)
cerrar_resultado(archivo, 1, 2, 0, despues)
cerrar_resultado(archivo, 2, 1, 1, despues)
b <- leer_bitacora(archivo)
print(b, row.names = FALSE)
p <- sapply(b[, c("p_local", "p_empate", "p_visitante")], as.numeric)
print(resumir(p, as.integer(b$resultado)), digits = 4, row.names = FALSE)
reintento <- try(registrar_pronostico(archivo, 1, "2030-01-02 20:00", "Equipo A", "Equipo B",
                                      c(0.9, 0.05, 0.05), antes), silent = TRUE)
cat("\nIntento de reescribir un pronóstico:", conditionMessage(attr(reintento, "condition")), "\n")

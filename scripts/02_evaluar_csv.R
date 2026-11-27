# Mide los aciertos de CUALQUIER archivo de pronósticos.
# Uso: Rscript scripts/02_evaluar_csv.R archivo.csv
# Columnas necesarias: p_local, p_empate, p_visitante (entre 0 y 1) y
# resultado (1 local, 2 empate, 3 visitante). Las filas sin resultado se omiten.
source("R/metricas.R")
args <- commandArgs(trailingOnly = TRUE)
archivo <- if (length(args)) args[1] else "ejemplos/pronosticos_elo.csv"
d <- read.csv(archivo)
columnas <- c("p_local", "p_empate", "p_visitante")
faltan <- setdiff(c(columnas, "resultado"), names(d))
if (length(faltan)) stop("Faltan columnas: ", paste(faltan, collapse = ", "))
pendientes <- is.na(d$resultado)
d <- d[!pendientes, ]
if (nrow(d) == 0) stop("Todavía no hay partidos con resultado.")
cat("Archivo:", archivo, "| evaluados:", nrow(d), "| pendientes:", sum(pendientes), "\n")
p <- as.matrix(d[, columnas])
print(resumir(p, d$resultado), digits = 4, row.names = FALSE)
cat("\nReferencia sin información (un tercio para cada resultado):\n")
u <- matrix(1 / 3, nrow(d), 3)
print(resumir(u, d$resultado)[, c("brier", "rps", "log_perdida")], digits = 4, row.names = FALSE)
cat("\nCalibración:\n")
print(calibracion(p, d$resultado), digits = 3, row.names = FALSE)
if (nrow(d) < 100) cat("\nCon menos de 100 partidos estas cifras cambian mucho.\n")

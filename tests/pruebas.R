source("R/nombres.R"); source("R/datos.R"); source("R/metricas.R")
source("R/modelos.R"); source("R/bitacora.R")
falla <- function(expr) inherits(try(expr, silent = TRUE), "try-error")

# Métricas con valores calculados a mano.
p <- rbind(c(1, 0, 0), c(1/3, 1/3, 1/3))
m <- puntajes(p, c(1, 1))
stopifnot(m$brier[1] == 0, m$rps[1] == 0, m$acierto == 1,
          abs(m$brier[2] - 2/3) < 1e-12, abs(m$rps[2] - 5/18) < 1e-12,
          abs(m$log_perdida[2] - log(3)) < 1e-12)
# RPS castiga más un error lejano que uno cercano.
stopifnot(puntajes(rbind(c(0, 0, 1)), 1)$rps > puntajes(rbind(c(0, 1, 0)), 1)$rps)
stopifnot(falla(puntajes(rbind(c(0.5, 0.5, 0.5)), 1)), falla(puntajes(rbind(c(1, 0, 0)), 4)))
d <- diferencia_bootstrap(p, p, c(1, 2), c("a", "b"), 100)
stopifnot(d$diferencia == 0, d$li_95 == 0, d$ls_95 == 0)

# Modelo: probabilidades válidas y sin fuga de información.
descargar_datos()
todo <- leer_partidos()
x <- elo_secuencial(todo)
corte <- as.Date("2025-01-01")
alterado <- todo; f <- alterado$fecha >= corte; alterado$resultado[f] <- 1L
y <- elo_secuencial(alterado)
stopifnot(identical(x$dif_elo[x$fecha <= corte], y$dif_elo[y$fecha <= corte]))
r <- pronosticar_elo(todo[todo$fecha < as.Date("2023-10-01"), ], "2023-24", 15, 60, 1400)
q <- as.matrix(r[, c("p_local", "p_empate", "p_visitante")])
stopifnot(q > 0, abs(rowSums(q) - 1) < 1e-10, cor(r$dif_elo, q[, 1]) > 0.9)

# Bitácora: no admite pronósticos tardíos, reescrituras ni probabilidades inválidas.
a <- tempfile(); antes <- como_utc("2030-01-01 12:00"); despues <- como_utc("2030-01-03 12:00")
registrar_pronostico(a, 1, "2030-01-02 20:00", "A", "B", c(.5, .3, .2), antes)
stopifnot(falla(registrar_pronostico(a, 1, "2030-01-02 20:00", "A", "B", c(.5, .3, .2), antes)),
          falla(registrar_pronostico(a, 2, "2030-01-02 20:00", "A", "B", c(.5, .3, .2), despues)),
          falla(registrar_pronostico(a, 3, "2030-01-02 20:00", "A", "B", c(.5, .5, .5), antes)),
          falla(cerrar_resultado(a, 1, 1, 0, antes)))
cerrar_resultado(a, 1, 1, 0, despues)
stopifnot(leer_bitacora(a)$resultado == "1", falla(cerrar_resultado(a, 1, 0, 1, despues)))
cat("Todas las pruebas pasaron.\n")

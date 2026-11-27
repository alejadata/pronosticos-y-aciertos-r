# Medición de aciertos para pronósticos de tres resultados.
# p: matriz n x 3 (local, empate, visitante); resultado: 1 local, 2 empate, 3 visitante.
validar_probabilidades <- function(p, resultado) {
  stopifnot(is.matrix(p), ncol(p) == 3, nrow(p) == length(resultado),
            !anyNA(p), !anyNA(resultado), p >= 0, p <= 1,
            abs(rowSums(p) - 1) < 0.005, resultado %in% 1:3)
}
observado <- function(resultado) diag(3)[resultado, , drop = FALSE]

# Puntajes partido a partido. En Brier, RPS y log-pérdida, menos es mejor.
puntajes <- function(p, resultado) {
  validar_probabilidades(p, resultado)
  o <- observado(resultado)
  data.frame(
    acierto = as.numeric(max.col(p, ties.method = "first") == resultado),
    brier = rowSums((p - o)^2),
    rps = ((p[, 1] - o[, 1])^2 + (p[, 1] + p[, 2] - o[, 1] - o[, 2])^2) / 2,
    log_perdida = -log(pmax(p[cbind(seq_along(resultado), resultado)], 1e-12)))
}
resumir <- function(p, resultado)
  data.frame(partidos = length(resultado), t(colMeans(puntajes(p, resultado))))

# Intervalo del 95 % para la diferencia media (modelo - referencia) con bootstrap
# por bloques: se remuestrean semanas completas, no partidos sueltos.
diferencia_bootstrap <- function(p_modelo, p_ref, resultado, bloque, repeticiones = 2000,
                                 semilla = 2026) {
  d <- puntajes(p_modelo, resultado) - puntajes(p_ref, resultado)
  suma <- rowsum(as.matrix(d), bloque)
  n <- as.vector(table(bloque)[rownames(suma)])
  set.seed(semilla)
  muestras <- replicate(repeticiones, {
    i <- sample.int(length(n), replace = TRUE)
    colSums(suma[i, , drop = FALSE]) / sum(n[i])
  })
  data.frame(metrica = colnames(d), diferencia = colMeans(d),
             li_95 = apply(muestras, 1, quantile, 0.025),
             ls_95 = apply(muestras, 1, quantile, 0.975), row.names = NULL)
}

# Calibración: de todo lo que se pronosticó cerca de x %, ¿qué porcentaje ocurrió?
calibracion <- function(p, resultado, cortes = seq(0, 1, 0.1)) {
  validar_probabilidades(p, resultado)
  prob <- as.vector(p); ocurrio <- as.vector(observado(resultado))
  grupo <- cut(prob, cortes, include.lowest = TRUE)
  t <- data.frame(intervalo = levels(grupo),
                  casos = as.vector(table(grupo)),
                  probabilidad_media = as.vector(tapply(prob, grupo, mean)),
                  frecuencia_observada = as.vector(tapply(ocurrio, grupo, mean)))
  t[t$casos > 0, ]
}

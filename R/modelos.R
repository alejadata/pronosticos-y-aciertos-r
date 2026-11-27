# Modelo Elo para tres resultados.
# 1) Cada equipo tiene un rating que se actualiza después de cada partido.
# 2) Una regresión logística ordinal convierte la diferencia de rating en
#    probabilidades de local, empate y visitante.

elo_secuencial <- function(partidos, k = 20, localia = 60, inicial_nuevo = 1450) {
  partidos <- partidos[order(partidos$fecha), ]
  dif <- numeric(nrow(partidos))
  for (liga in unique(partidos$liga)) {
    filas <- which(partidos$liga == liga)
    primera <- min(partidos$temporada[filas])
    ratings <- new.env()
    for (f in filas) {
      l <- partidos$local[f]; v <- partidos$visitante[f]
      partida <- if (partidos$temporada[f] == primera) 1500 else inicial_nuevo
      rl <- if (is.null(ratings[[l]])) partida else ratings[[l]]
      rv <- if (is.null(ratings[[v]])) partida else ratings[[v]]
      d <- rl + localia - rv
      dif[f] <- d                       # diferencia ANTES de jugar
      esperado <- 1 / (1 + 10^(-d / 400))
      puntos <- c(1, 0.5, 0)[partidos$resultado[f]]
      ratings[[l]] <- rl + k * (puntos - esperado)
      ratings[[v]] <- rv - k * (puntos - esperado)
    }
  }
  partidos$dif_elo <- dif
  partidos
}

# Logística ordinal: visitante < empate < local.
ajustar_ordinal <- function(dif, resultado) {
  x <- dif / 400
  y <- 4 - resultado                    # 1 visitante, 2 empate, 3 local
  perdida <- function(par) {
    c1 <- par[1]; c2 <- c1 + exp(par[2]); eta <- par[3] * x
    a <- plogis(c1 - eta); b <- plogis(c2 - eta)
    p <- ifelse(y == 1, a, ifelse(y == 2, b - a, 1 - b))
    -sum(log(pmax(p, 1e-12)))
  }
  o <- optim(c(-0.8, 0, 1.5), perdida, method = "BFGS", control = list(maxit = 500, reltol = 1e-12))
  stopifnot(o$convergence == 0)
  o$par
}

predecir_ordinal <- function(par, dif) {
  c1 <- par[1]; c2 <- c1 + exp(par[2]); eta <- par[3] * dif / 400
  a <- plogis(c1 - eta); b <- plogis(c2 - eta)
  cbind(p_local = 1 - b, p_empate = b - a, p_visitante = a)
}

# Pronóstico semana a semana: la regresión y la referencia usan solo semanas anteriores.
pronosticar_elo <- function(partidos, temporadas, k, localia, inicial_nuevo) {
  p <- elo_secuencial(partidos, k, localia, inicial_nuevo)
  p$semana <- as.character(p$fecha - (as.POSIXlt(p$fecha)$wday + 6) %% 7)
  quemado <- min(p$temporada)           # la primera temporada solo calienta los ratings
  evaluar <- p$temporada %in% temporadas
  salida <- list()
  for (s in sort(unique(p$semana[evaluar]))) {
    historial <- p[p$fecha < as.Date(s) & p$temporada != quemado, ]
    bloque <- p[evaluar & p$semana == s, ]
    par <- ajustar_ordinal(historial$dif_elo, historial$resultado)
    bloque <- cbind(bloque, predecir_ordinal(par, bloque$dif_elo))
    base <- t(vapply(bloque$liga, function(l)
      tabulate(historial$resultado[historial$liga == l], 3) / sum(historial$liga == l),
      numeric(3)))
    bloque$base_local <- base[, 1]; bloque$base_empate <- base[, 2]
    bloque$base_visitante <- base[, 3]
    salida[[s]] <- bloque
  }
  r <- do.call(rbind, salida); rownames(r) <- NULL; r
}

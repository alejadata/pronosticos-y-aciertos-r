# Bitácora de pronósticos: se registran antes del partido y no se pueden reescribir.
COLUMNAS_BITACORA <- c("id", "inicio_utc", "local", "visitante",
                       "p_local", "p_empate", "p_visitante", "registrado_utc", "resultado")

leer_bitacora <- function(archivo) {
  if (!file.exists(archivo)) {
    vacia <- as.data.frame(setNames(rep(list(character()), 9), COLUMNAS_BITACORA))
    return(vacia)
  }
  read.csv(archivo, colClasses = "character", na.strings = "")
}
guardar_bitacora <- function(b, archivo) write.csv(b, archivo, row.names = FALSE, na = "")
como_utc <- function(x) as.POSIXct(x, format = "%Y-%m-%d %H:%M", tz = "UTC")

registrar_pronostico <- function(archivo, id, inicio_utc, local, visitante, p, ahora = Sys.time()) {
  b <- leer_bitacora(archivo)
  if (as.character(id) %in% b$id) stop("El pronóstico ", id, " ya existe y no se puede cambiar.")
  inicio <- como_utc(inicio_utc)
  if (is.na(inicio)) stop("inicio_utc debe tener el formato AAAA-MM-DD HH:MM")
  if (ahora >= inicio) stop("El partido ya empezó: no se registran pronósticos tardíos.")
  if (length(p) != 3 || anyNA(p) || any(p < 0 | p > 1) || abs(sum(p) - 1) > 0.005)
    stop("Se necesitan tres probabilidades que sumen 1.")
  nueva <- data.frame(id = as.character(id), inicio_utc = inicio_utc, local = local,
                      visitante = visitante, p_local = as.character(p[1]),
                      p_empate = as.character(p[2]), p_visitante = as.character(p[3]),
                      registrado_utc = format(ahora, "%Y-%m-%d %H:%M", tz = "UTC"),
                      resultado = NA_character_)
  guardar_bitacora(rbind(b, nueva), archivo)
  invisible(nueva)
}

cerrar_resultado <- function(archivo, id, goles_local, goles_visitante, ahora = Sys.time()) {
  b <- leer_bitacora(archivo)
  i <- match(as.character(id), b$id)
  if (is.na(i)) stop("No existe el pronóstico ", id)
  if (!is.na(b$resultado[i])) stop("El resultado de ", id, " ya estaba cerrado.")
  if (ahora <= como_utc(b$inicio_utc[i])) stop("El partido aún no empieza.")
  b$resultado[i] <- as.character(if (goles_local > goles_visitante) 1 else
                                 if (goles_local == goles_visitante) 2 else 3)
  guardar_bitacora(b, archivo)
  invisible(b[i, ])
}

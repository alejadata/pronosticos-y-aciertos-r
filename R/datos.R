# Descarga y lectura de resultados de openfootball (dominio público).
# La versión de los datos queda fijada a un commit para que las cifras se puedan reproducir.
VERSION_DATOS <- "e6744429ee395bc86f247348c6184bb08d4eb361"
LIGAS <- c(en.1 = "Premier League", es.1 = "LaLiga", de.1 = "Bundesliga", fr.1 = "Ligue 1")
TEMPORADAS <- c("2018-19", "2019-20", "2020-21", "2021-22",
                "2022-23", "2023-24", "2024-25", "2025-26")

descargar_datos <- function(carpeta = "datos") {
  dir.create(carpeta, showWarnings = FALSE)
  for (temporada in TEMPORADAS) for (liga in names(LIGAS)) {
    destino <- file.path(carpeta, sprintf("%s_%s.json", temporada, liga))
    if (file.exists(destino)) next
    url <- sprintf("https://raw.githubusercontent.com/openfootball/football.json/%s/%s/%s.json",
                   VERSION_DATOS, temporada, liga)
    temporal <- paste0(destino, ".parcial")
    download.file(url, temporal, mode = "wb", quiet = TRUE)
    file.rename(temporal, destino)
  }
}

# El marcador llega como {"ft": [g1, g2], ...} o, en algunos partidos, como lista [g1, g2].
marcador_final <- function(s) {
  if (is.null(s)) return(c(NA, NA))
  final <- if (!is.null(names(s))) s[["ft"]] else s
  if (length(final) != 2) return(c(NA, NA))
  as.integer(unlist(final))
}

leer_partidos <- function(carpeta = "datos") {
  tablas <- list()
  for (temporada in TEMPORADAS) for (liga in names(LIGAS)) {
    crudo <- jsonlite::fromJSON(file.path(carpeta, sprintf("%s_%s.json", temporada, liga)),
                                simplifyVector = FALSE)$matches
    goles <- vapply(crudo, function(m) marcador_final(m$score), integer(2))
    tablas[[length(tablas) + 1]] <- data.frame(
      liga = liga, temporada = temporada,
      fecha = as.Date(vapply(crudo, function(m) m$date, "")),
      local = normalizar(vapply(crudo, function(m) m$team1, "")),
      visitante = normalizar(vapply(crudo, function(m) m$team2, "")),
      goles_local = goles[1, ], goles_visitante = goles[2, ])
  }
  todo <- do.call(rbind, tablas)
  sin_marcador <- is.na(todo$goles_local) | is.na(todo$goles_visitante)
  todo <- todo[!sin_marcador, ]
  attr(todo, "sin_marcador") <- sum(sin_marcador)
  todo$resultado <- ifelse(todo$goles_local > todo$goles_visitante, 1L,
                    ifelse(todo$goles_local == todo$goles_visitante, 2L, 3L))
  todo <- todo[order(todo$fecha, todo$liga, todo$local), ]
  rownames(todo) <- NULL
  todo
}

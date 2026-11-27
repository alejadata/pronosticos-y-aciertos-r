source("R/nombres.R"); source("R/datos.R"); source("R/metricas.R"); source("R/modelos.R")
descargar_datos()
partidos <- leer_partidos()
dir.create("salidas", showWarnings = FALSE)
modelo <- c("p_local", "p_empate", "p_visitante")
referencia <- c("base_local", "base_empate", "base_visitante")

# 1) Parámetros del Elo elegidos en 2022-23.
rejilla <- expand.grid(k = c(10, 20, 30, 40, 50), localia = c(60, 100, 160, 250),
                       inicial_nuevo = c(1200, 1250, 1300, 1400))
rejilla$rps <- mapply(function(k, h, n) {
  r <- pronosticar_elo(partidos, "2022-23", k, h, n)
  resumir(as.matrix(r[, modelo]), r$resultado)$rps
}, rejilla$k, rejilla$localia, rejilla$inicial_nuevo)
mejor <- rejilla[which.min(rejilla$rps), ]
write.csv(rejilla, "salidas/validacion_2022-23.csv", row.names = FALSE)
cat("Parámetros elegidos: k =", mejor$k, " localía =", mejor$localia,
    " rating de ascendidos =", mejor$inicial_nuevo, "\n")

# 2) Prueba en 2023-24, 2024-25 y 2025-26.
r <- pronosticar_elo(partidos, c("2023-24", "2024-25", "2025-26"),
                     mejor$k, mejor$localia, mejor$inicial_nuevo)
pm <- as.matrix(r[, modelo]); pb <- as.matrix(r[, referencia])
tabla <- rbind(cbind(pronostico = "Modelo Elo", resumir(pm, r$resultado)),
               cbind(pronostico = "Frecuencias históricas", resumir(pb, r$resultado)))
write.csv(tabla, "salidas/resumen_aciertos.csv", row.names = FALSE)
print(tabla, digits = 4, row.names = FALSE)

por_temporada <- do.call(rbind, lapply(split(seq_len(nrow(r)), r$temporada), function(i)
  cbind(temporada = r$temporada[i][1], resumir(pm[i, ], r$resultado[i]))))
write.csv(por_temporada, "salidas/aciertos_por_temporada.csv", row.names = FALSE)
print(por_temporada, digits = 4, row.names = FALSE)

dif <- diferencia_bootstrap(pm, pb, r$resultado, r$semana)
write.csv(dif, "salidas/diferencia_modelo_referencia.csv", row.names = FALSE)
print(dif, digits = 4, row.names = FALSE)

cal <- calibracion(pm, r$resultado)
write.csv(cal, "salidas/calibracion.csv", row.names = FALSE)
print(cal, digits = 3, row.names = FALSE)
png("salidas/calibracion.png", width = 1100, height = 1000, res = 150)
par(mar = c(4.5, 4.5, 2, 1))
plot(c(0, 1), c(0, 1), type = "l", lty = 2, col = "grey60", main = "Calibración del modelo Elo",
     xlab = "Probabilidad pronosticada", ylab = "Frecuencia observada")
ic <- 1.96 * sqrt(cal$frecuencia_observada * (1 - cal$frecuencia_observada) / cal$casos)
segments(cal$probabilidad_media, cal$frecuencia_observada - ic,
         cal$probabilidad_media, cal$frecuencia_observada + ic, col = "#0072B2")
points(cal$probabilidad_media, cal$frecuencia_observada, pch = 16, col = "#0072B2")
text(cal$probabilidad_media, cal$frecuencia_observada, cal$casos, pos = 4, cex = 0.65)
invisible(dev.off())

ejemplo <- r[, c("liga", "temporada", "fecha", "local", "visitante", modelo, "resultado")]
ejemplo[modelo] <- round(ejemplo[modelo], 4)
write.csv(ejemplo, "ejemplos/pronosticos_elo.csv", row.names = FALSE)

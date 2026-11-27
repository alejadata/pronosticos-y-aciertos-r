# Modelo de pronósticos y medición de aciertos en R

Un pronóstico sirve si se puede medir. Este proyecto tiene dos partes: un modelo Elo que asigna probabilidades de local, empate y visitante, y un conjunto de herramientas para comprobar qué tan buenas fueron esas probabilidades. La parte de medición funciona con cualquier archivo de pronósticos.

## Resultado principal

En 4.105 partidos de cuatro ligas europeas (2023-24 a 2025-26):

| Pronóstico | Acierto | Brier | RPS | Log-pérdida |
|---|---|---|---|---|
| Modelo Elo | 52,3 % | 0,588 | 0,2012 | 0,986 |
| Frecuencias históricas | 43,8 % | 0,648 | 0,2304 | 1,071 |

Diferencia del modelo frente a la referencia, con intervalo del 95 % (bootstrap por semanas):

| Métrica | Diferencia | Intervalo 95 % |
|---|---|---|
| Acierto (puntos porcentuales) | 8,5 | 6,9 a 10,0 |
| Brier | -0,0600 | -0,0676 a -0,0524 |
| RPS | -0,0292 | -0,0329 a -0,0255 |
| Log-pérdida | -0,0848 | -0,0955 a -0,0739 |

En acierto, una diferencia positiva favorece al modelo. En las demás métricas lo favorece una negativa.

Por temporada:

| Temporada | Partidos | Acierto | RPS |
|---|---|---|---|
| 2023-24 | 1.372 | 52,6 % | 0,1965 |
| 2024-25 | 1.362 | 53,5 % | 0,2029 |
| 2025-26 | 1.371 | 50,8 % | 0,2043 |

## Calibración

![Calibración del modelo Elo](salidas/calibracion.png)

Si el modelo dice 30 %, ese resultado debería ocurrir cerca de 30 de cada 100 veces. Cada punto agrupa probabilidades similares (cada partido aporta tres) y el número indica cuántos casos hay. En los grupos con pocos casos el margen de error es grande.

## Qué mide cada métrica

| Métrica | Pregunta que responde | Mejor |
|---|---|---|
| Acierto | ¿El resultado más probable fue el que ocurrió? | Mayor |
| Brier | ¿Qué tan lejos quedaron las tres probabilidades de lo ocurrido? | Menor |
| RPS | Como Brier, pero respeta el orden: fallar por un empate cuesta menos que fallar por el resultado opuesto. | Menor |
| Log-pérdida | ¿Cuánta probabilidad se le dio a lo que pasó? Castiga la confianza equivocada. | Menor |
| Calibración | ¿Las probabilidades coinciden con las frecuencias reales? | Cerca de la diagonal |

## Medir tus propios pronósticos

Prepara un CSV con las columnas `p_local`, `p_empate`, `p_visitante` (entre 0 y 1) y `resultado` (1 local, 2 empate, 3 visitante) y ejecuta:

```bash
Rscript scripts/02_evaluar_csv.R mis_pronosticos.csv
```

En `ejemplos/pronosticos_elo.csv` hay un archivo completo de muestra.

## Bitácora de pronósticos

`R/bitacora.R` guarda cada pronóstico antes del partido y protege el historial desde sus funciones:

- `registrar_pronostico()` rechaza pronósticos tardíos, repetidos o cuyas probabilidades no sumen 1.
- `cerrar_resultado()` anota el marcador una sola vez, después del inicio.

Las horas van en UTC. El control actúa sobre quien usa estas funciones; el CSV se puede editar a mano, así que para dejar evidencia conviene subirlo a Git después de cada registro. Hay un ejemplo en `scripts/03_bitacora_ejemplo.R`.

## Método

- Rating Elo por liga, actualizado partido a partido.
- Una regresión logística ordinal convierte la diferencia de rating en tres probabilidades.
- La regresión se vuelve a ajustar cada semana solo con partidos anteriores. La temporada 2018-19 sirve para iniciar los ratings.
- `k = 40`, ventaja de local `250` y rating inicial de ascendidos `1200` se eligieron con 2022-23. Las mejores combinaciones quedaron casi empatadas en esa temporada, y dos valores elegidos están en el borde de la rejilla, así que no conviene leerlos como estimaciones precisas.

## Cómo ejecutarlo

Necesitas R 4.2 o posterior y el paquete `jsonlite`. Desde la carpeta del repositorio:

```bash
Rscript tests/pruebas.R
Rscript scripts/01_backtest.R
Rscript scripts/02_evaluar_csv.R
Rscript scripts/03_bitacora_ejemplo.R
```

## Datos y limitaciones

Resultados de [openfootball/football.json](https://github.com/openfootball/football.json) (dominio público), en una versión fija; se descargan al ejecutar. Se excluyen 112 partidos sin marcador. El modelo usa solo resultados: no considera goles, lesiones ni alineaciones. Es un ejercicio estadístico, no una recomendación de apuestas.

## Autoría

Proyecto de Alejandra González, analista de datos y estadística. Más sobre mi trabajo: [alejadata.pro](https://alejadata.pro/).

## Más analítica deportiva

- [Fútbol: modelo de goles Dixon-Coles](https://github.com/alejadata/analitica-futbol-r)
- [NBA: rating Elo y descanso](https://github.com/alejadata/analitica-nba-r)
- [Béisbol MLB: expectativa pitagórica](https://github.com/alejadata/analitica-beisbol-mlb-r)

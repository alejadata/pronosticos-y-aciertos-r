# openfootball escribe algunos clubes de forma distinta según la temporada.
# Sin esta tabla, el modelo los trataría como equipos diferentes.
EQUIVALENCIAS <- c(
  "Aston Villa" = "Aston Villa FC",
  "Brighton & Hove Albion" = "Brighton & Hove Albion FC",
  "Leicester City" = "Leicester City FC",
  "Manchester City" = "Manchester City FC",
  "Manchester United" = "Manchester United FC",
  "Newcastle United" = "Newcastle United FC",
  "Norwich City" = "Norwich City FC",
  "Sheffield United" = "Sheffield United FC",
  "Tottenham Hotspur" = "Tottenham Hotspur FC",
  "West Ham United" = "West Ham United FC",
  "Wolverhampton Wanderers" = "Wolverhampton Wanderers FC",
  "Atlético Madrid" = "Club Atlético de Madrid",
  "CD Alavés" = "Deportivo Alavés",
  "Espanyol Barcelona" = "RCD Espanyol de Barcelona",
  "RC Celta" = "RC Celta de Vigo",
  "Rayo Vallecano" = "Rayo Vallecano de Madrid",
  "Real Betis" = "Real Betis Balompié",
  "Real Madrid" = "Real Madrid CF",
  "Real Sociedad" = "Real Sociedad de Fútbol",
  "Real Valladolid" = "Real Valladolid CF",
  "1899 Hoffenheim" = "TSG 1899 Hoffenheim",
  "Bayer Leverkusen" = "Bayer 04 Leverkusen",
  "Bayern München" = "FC Bayern München",
  "Bor. Mönchengladbach" = "Borussia Mönchengladbach",
  "Werder Bremen" = "SV Werder Bremen",
  "AS Monaco" = "AS Monaco FC",
  "Olympique Marseille" = "Olympique de Marseille",
  "Paris Saint-Germain" = "Paris Saint-Germain FC",
  "RC Lens" = "Racing Club de Lens",
  "RC Strasbourg" = "RC Strasbourg Alsace",
  "Stade Rennais" = "Stade Rennais FC 1901")

normalizar <- function(nombres) {
  cambia <- nombres %in% names(EQUIVALENCIAS)
  nombres[cambia] <- unname(EQUIVALENCIAS[nombres[cambia]])
  nombres
}

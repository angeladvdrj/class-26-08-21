# Download and plot 10 years of daily weather data for Sarasota, Florida.

latitude <- 27.3364
longitude <- -82.5307
timezone <- "America/New_York"

end_date <- Sys.Date() - 1
start_date <- end_date - (10 * 365)

weather_url <- paste0(
  "https://archive-api.open-meteo.com/v1/archive?",
  "latitude=", latitude,
  "&longitude=", longitude,
  "&start_date=", start_date,
  "&end_date=", end_date,
  "&daily=temperature_2m_max,temperature_2m_min,temperature_2m_mean,precipitation_sum",
  "&temperature_unit=fahrenheit",
  "&precipitation_unit=inch",
  "&timezone=", timezone
)

json_file <- tempfile(fileext = ".json")
csv_file <- "sarasota_weather_10_years.csv"

download.file(weather_url, json_file, mode = "wb", quiet = TRUE)

weather_response <- jsonlite::fromJSON(json_file)
weather <- as.data.frame(weather_response$daily)
weather$time <- as.Date(weather$time)

write.csv(weather, csv_file, row.names = FALSE)

cat("Downloaded", nrow(weather), "daily observations from", as.character(start_date),
  "through", as.character(end_date), "\n")
cat("Saved", csv_file, "\n")
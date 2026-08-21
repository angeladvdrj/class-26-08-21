# Download and plot the previous seven complete days of hourly weather data
# for Sarasota, Florida.

latitude <- 27.3364
longitude <- -82.5307
timezone <- "America/New_York"

end_date <- Sys.Date() - 1
start_date <- end_date - 6

weather_url <- paste0(
  "https://archive-api.open-meteo.com/v1/archive?",
  "latitude=", latitude,
  "&longitude=", longitude,
  "&start_date=", start_date,
  "&end_date=", end_date,
  "&hourly=temperature_2m,relative_humidity_2m,precipitation,windspeed_10m",
  "&temperature_unit=fahrenheit",
  "&windspeed_unit=mph",
  "&precipitation_unit=inch",
  "&timezone=", timezone
)

json_file <- tempfile(fileext = ".json")
csv_file <- "sarasota_weather_last_week.csv"
png_file <- "sarasota_weather_last_week.png"

download.file(weather_url, json_file, mode = "wb", quiet = TRUE)

weather_response <- jsonlite::fromJSON(json_file)
weather <- as.data.frame(weather_response$hourly)
weather$time <- as.POSIXct(
  weather$time,
  format = "%Y-%m-%dT%H:%M",
  tz = timezone
)
write.csv(weather, csv_file, row.names = FALSE)

png(png_file, width = 1000, height = 700)
par(mfrow = c(2, 1), mar = c(4, 4, 3, 1))

plot(
  weather$time,
  weather$temperature_2m,
  type = "l",
  col = "firebrick",
  lwd = 2,
  xlab = "Date and time",
  ylab = "Temperature (F)",
  main = "Sarasota, Florida: Hourly Weather"
)
grid()

plot(
  weather$time,
  weather$precipitation,
  type = "h",
  col = "steelblue",
  lwd = 3,
  xlab = "Date and time",
  ylab = "Precipitation (in)",
  main = "Hourly Precipitation"
)
grid()

dev.off()

cat("Downloaded", nrow(weather), "hourly observations from", as.character(start_date),
  "through", as.character(end_date), "\n")
cat("Saved", csv_file, "and", png_file, "\n")
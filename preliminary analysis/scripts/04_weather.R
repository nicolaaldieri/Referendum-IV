# =====================================================================
#  04_weather.R -- rainfall on referendum days (second instrument, feasibility)
#
#  Run from scripts/ after 02_build_panel.R:   Rscript 04_weather.R
#  1. Municipal coordinates from the GeoNames gazetteer (ADM3 = comune; CC BY 4.0),
#     matched to the panel by region + normalised name.
#  2. Coordinates snapped to the 0.25-degree ERA5 grid; one request per batch of
#     grid cells and referendum day(s) to the Open-Meteo historical-weather API
#     (https://archive-api.open-meteo.com/v1/archive, models=era5, daily
#     precipitation_sum, Europe/Rome calendar days). Raw JSON is kept in
#     data/raw/weather/. Requests are spaced to stay well below the free-tier
#     limits (600 calls/min, 5,000/hour, 10,000/day).
#  Output: data/processed/municipal_coordinates.csv.gz,
#          data/processed/rain_by_municipality.csv.gz
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
  library(curl)
  library(stringi)
})

root <- normalizePath("..")
raw  <- file.path(root, "data", "raw")
proc <- file.path(root, "data", "processed")
wdir <- file.path(raw, "weather"); dir.create(wdir, showWarnings = FALSE)

nkey <- function(x) gsub("[^A-Z]", "", toupper(stri_trans_general(as.character(x), "Latin-ASCII")))

# --- 1. GeoNames ADM3 -----------------------------------------------------
tmp <- tempfile(); dir.create(tmp)
unzip(file.path(raw, "geonames", "IT.zip"), files = "IT.txt", exdir = tmp)
gn <- fread(file.path(tmp, "IT.txt"), sep = "\t", header = FALSE, quote = "",
            encoding = "UTF-8", colClasses = "character")
setnames(gn, c("geonameid", "name", "asciiname", "alternatenames", "lat", "lon", "fclass",
               "fcode", "cc", "cc2", "admin1", "admin2", "admin3", "admin4", "population",
               "elevation", "dem", "tz", "moddate"))
gn <- gn[fcode == "ADM3"]
reg_of <- c("01" = "ABRUZZO", "02" = "BASILICATA", "03" = "CALABRIA", "04" = "CAMPANIA",
            "05" = "EMILIAROMAGNA", "06" = "FRIULIVENEZIAGIULIA", "07" = "LAZIO",
            "08" = "LIGURIA", "09" = "LOMBARDIA", "10" = "MARCHE", "11" = "MOLISE",
            "12" = "PIEMONTE", "13" = "PUGLIA", "14" = "SARDEGNA", "15" = "SICILIA",
            "16" = "TOSCANA", "17" = "TRENTINOALTOADIGE", "18" = "UMBRIA",
            "19" = "VALLEDAOSTA", "20" = "VENETO")
gn[, rk := reg_of[admin1]]
gn[, lat := as.numeric(lat)][, lon := as.numeric(lon)]
# GeoNames names sometimes carry a "Comune di" prefix; strip it
gn[, nm := sub("^COMUNEDI", "", nkey(name))]
gn[, nm2 := sub("^COMUNEDI", "", nkey(asciiname))]

pan <- fread(file.path(proc, "panel.csv.gz"))
munis <- unique(pan[, .(key, rk = sub("\\|.*", "", key), ck = sub(".*\\|", "", key))])
g1 <- gn[!duplicated(paste(rk, nm)) & !paste(rk, nm) %in% gn[duplicated(paste(rk, nm)), paste(rk, nm)]]
m <- merge(munis, g1[, .(rk, ck = nm, lat, lon, istat = admin3, sigla = admin2)],
           by = c("rk", "ck"), all.x = TRUE)
# second pass on the ASCII name
miss <- m[is.na(lat), .(key, rk, ck)]
g2 <- gn[!duplicated(paste(rk, nm2))]
m2 <- merge(miss, g2[, .(rk, ck = nm2, lat, lon, istat = admin3, sigla = admin2)], by = c("rk", "ck"))
m <- rbind(m[!is.na(lat)], m2, fill = TRUE)
m <- merge(munis[, .(key)], m[, .(key, lat, lon, istat, sigla)], by = "key", all.x = TRUE)
cat(sprintf("Coordinates matched: %d of %d panel municipalities (%.1f%%)\n",
            sum(!is.na(m$lat)), nrow(m), 100 * mean(!is.na(m$lat))))
in22 <- unique(pan[ref_id == "2022", key])
cat(sprintf("... among municipalities existing in 2022: %d of %d\n",
            sum(!is.na(m[key %in% in22]$lat)), length(in22)))
fwrite(m, file.path(proc, "municipal_coordinates.csv.gz"))

# --- 2. Open-Meteo archive (ERA5) ----------------------------------------
m[, `:=`(glat = round(lat * 4) / 4, glon = round(lon * 4) / 4)]
cells <- unique(m[!is.na(glat), .(glat, glon)])
cells[, cell := .I]
cat("Unique ERA5 grid cells:", nrow(cells), "\n")

days <- list("2016A" = c("2016-04-17", "2016-04-17"), "2016D" = c("2016-12-04", "2016-12-04"),
             "2020"  = c("2020-09-20", "2020-09-21"), "2022"  = c("2022-06-12", "2022-06-12"),
             "2025"  = c("2025-06-08", "2025-06-09"), "2026"  = c("2026-03-22", "2026-03-23"))

ua <- "Mozilla/5.0 (compatible; academic-research-script)"
get_json <- function(url, tries = 6) {
  for (k in seq_len(tries)) {
    h <- new_handle(useragent = ua, timeout = 120)
    r <- tryCatch(curl_fetch_memory(url, handle = h), error = function(e) NULL)
    if (!is.null(r) && r$status_code == 200) return(rawToChar(r$content))
    wait <- 30 * k
    message(sprintf("  status %s; retry in %d s", if (is.null(r)) "error" else r$status_code, wait))
    Sys.sleep(wait)
  }
  stop("request failed: ", url)
}

batch <- 100
out <- list()
for (r in names(days)) {
  for (b in split(cells$cell, ceiling(seq_along(cells$cell) / batch))) {
    f <- file.path(wdir, sprintf("era5_%s_cells_%04d_%04d.json", r, min(b), max(b)))
    if (!file.exists(f)) {
      url <- paste0("https://archive-api.open-meteo.com/v1/archive?",
                    "latitude=", paste(cells$glat[b], collapse = ","),
                    "&longitude=", paste(cells$glon[b], collapse = ","),
                    "&start_date=", days[[r]][1], "&end_date=", days[[r]][2],
                    "&daily=precipitation_sum&timezone=Europe%2FRome&models=era5")
      writeLines(get_json(url), f)
      Sys.sleep(12)    # about 500 locations per minute at most
    }
    js <- fromJSON(f, simplifyVector = FALSE)
    if (!is.null(js$latitude)) js <- list(js)      # single-location response
    out[[f]] <- rbindlist(lapply(seq_along(js), function(j) {
      p <- unlist(lapply(js[[j]]$daily$precipitation_sum, function(z) if (is.null(z)) NA_real_ else z))
      data.table(ref_id = r, cell = b[j], rain_mm = sum(p), rain_day1 = p[1])
    }))
  }
  message("done ", r)
}
rain <- rbindlist(out)
rain <- merge(rain, cells, by = "cell")
rain_m <- merge(m[!is.na(glat), .(key, glat, glon)], rain, by = c("glat", "glon"), allow.cartesian = TRUE)
fwrite(rain_m[, .(key, ref_id, rain_mm, rain_day1, glat, glon)],
       file.path(proc, "rain_by_municipality.csv.gz"))
print(rain_m[, .(mean_mm = mean(rain_mm), share_wet = mean(rain_mm > 1), max = max(rain_mm)), by = ref_id])

# =====================================================================
# 3. Map of concurrency episodes (municipal coordinates)
# =====================================================================
suppressPackageStartupMessages({ library(ggplot2); library(fixest) })
figs <- file.path(root, "output", "figures"); tabs <- file.path(root, "output", "tables")
theme_set(theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank(),
                                                legend.position = "bottom"))
att <- unique(pan[ref_id == "2022" & q == 1, .(key, conc22, conc20, conc25)])
mp <- merge(m[!is.na(lat)], att, by = "key")
mp[, grp := factor(fifelse(conc22 == 1, "Mayoral election on 12 June 2022 (referendum day)",
                           fifelse(conc20 == 1, "Mayoral election on 20 Sept. 2020 (referendum day)",
                                   "No concurrent election in 2020 or 2022")),
                   levels = c("No concurrent election in 2020 or 2022",
                              "Mayoral election on 20 Sept. 2020 (referendum day)",
                              "Mayoral election on 12 June 2022 (referendum day)"))]
setorder(mp, grp)
pm <- ggplot(mp, aes(lon, lat, colour = grp, size = grp)) + geom_point(alpha = 0.8, stroke = 0) +
  scale_colour_manual(values = c("grey80", "#C46A00", "#0046AD"), name = NULL) +
  scale_size_manual(values = c(0.35, 0.8, 0.8), name = NULL) +
  coord_quickmap() + labs(x = NULL, y = NULL) +
  guides(colour = guide_legend(ncol = 1, override.aes = list(size = 2.5)), size = "none") +
  theme(axis.text = element_blank(), panel.grid.major = element_blank())
ggsave(file.path(figs, "fig_map_concurrency.pdf"), pm, width = 4.6, height = 5.2)

# =====================================================================
# 4. Rain as an instrument for turnout: first stage (feasibility)
# =====================================================================
rr <- pan[balanced == 1 & ref_id %in% names(days),
          .(turnout = mean(turnout), yes_pe = mean(yes_pe), valid_pe = mean(valid_pe),
            conc = max(concurrent), quorum = quorum[1]), by = .(key, ref_id)]
rr <- merge(rr, rain_m[, .(key, ref_id, rain_mm, glat, glon)], by = c("key", "ref_id"))
rr[, `:=`(cell = paste(glat, glon), wet = as.integer(rain_mm > 1), lrain = log1p(rain_mm),
          prov = sub("^[^|]*\\|([^|]*)\\|.*$", "\\1", key), reg = sub("\\|.*$", "", key))]
fsr <- list(
  "Wet day (> 1 mm), municipality + referendum FE" = feols(turnout ~ wet + conc | key + ref_id, rr, cluster = ~cell),
  "log(1 + mm), municipality + referendum FE" = feols(turnout ~ lrain + conc | key + ref_id, rr, cluster = ~cell),
  "log(1 + mm), municipality + region-by-referendum FE" = feols(turnout ~ lrain + conc | key + reg^ref_id, rr, cluster = ~cell),
  "log(1 + mm), quorum referendums only (2016A, 2022, 2025)" = feols(turnout ~ lrain + conc | key + ref_id, rr[quorum == TRUE], cluster = ~cell),
  "log(1 + mm), no-quorum referendums only (2016D, 2020, 2026)" = feols(turnout ~ lrain + conc | key + ref_id, rr[quorum == FALSE], cluster = ~cell))
rain_fs <- rbindlist(lapply(names(fsr), function(nm) {
  mm <- fsr[[nm]]; v <- names(coef(mm))[1]
  data.table(spec = nm, coef = coef(mm)[v], se = se(mm)[v], F = (coef(mm)[v] / se(mm)[v])^2, n = nobs(mm))
}))
# share of municipalities with any rain, by referendum
wet_share <- rr[, .(share_wet = mean(wet), mean_mm = mean(rain_mm), sd_lrain = sd(lrain)), by = ref_id]
# 2SLS: YES votes per elector on valid votes per elector, rain-instrumented (quorum referendums)
iv_rain <- feols(yes_pe ~ conc | key + ref_id | valid_pe ~ lrain, rr[quorum == TRUE], cluster = ~cell)
rain_fs <- rbind(rain_fs, data.table(spec = "2SLS YES share of rain-compliers (quorum referendums)",
                                     coef = coef(iv_rain)["fit_valid_pe"], se = se(iv_rain)["fit_valid_pe"],
                                     F = fitstat(iv_rain, "ivwald")[[1]]$stat, n = nobs(iv_rain)))
fwrite(rain_fs, file.path(tabs, "rain_first_stage.csv")); fwrite(wet_share, file.path(tabs, "rain_by_referendum.csv"))
print(rain_fs); print(wet_share)
writeLines(rain_fs[, sprintf("%s & %s & %s & %s & %s \\\\", spec,
                             formatC(100 * coef, format = "f", digits = 2), formatC(100 * se, format = "f", digits = 2),
                             formatC(F, format = "f", digits = 1), format(n, big.mark = ","))],
           file.path(tabs, "tab_rain.tex"))

# binned scatter: residualised turnout vs residualised log rain
rr[, t_res := resid(feols(turnout ~ conc | key + ref_id, rr))]
rr[, r_res := resid(feols(lrain ~ 1 | key + ref_id, rr))]
rr[, bin := cut(r_res, quantile(r_res, seq(0, 1, 0.05)), include.lowest = TRUE)]
bs <- rr[, .(x = mean(r_res), y = mean(t_res)), by = bin]
pr <- ggplot(bs, aes(x, 100 * y)) + geom_hline(yintercept = 0, colour = "grey70") +
  geom_point(colour = "#0046AD", size = 2) + geom_smooth(method = "lm", se = FALSE, colour = "#C46A00", linewidth = 0.6) +
  labs(x = "log(1 + rain mm), net of municipality and referendum FE",
       y = "Turnout, net of FE (pp)")
ggsave(file.path(figs, "fig_rain_first_stage.pdf"), pr, width = 4.8, height = 3.2)

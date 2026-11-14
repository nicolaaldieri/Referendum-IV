# =====================================================================
#  01_download.R -- download the raw data (Eligendo open data, GeoNames)
#
#  Run from the scripts/ directory:   Rscript 01_download.R
#  Output: data/raw/eligendo/<type>/<file>.zip (as downloaded),
#          data/raw/eligendo/extracted/<file>/... (unzipped, sanitised names),
#          data/raw/geonames/IT.zip, data/raw/download_log.csv
#
#  Sources (all open data):
#   * Ministry of the Interior, Eligendo open data (Dipartimento per gli Affari
#     Interni e Territoriali). File list: https://elezionistorico.interno.gov.it/
#     eligendo/opendata.php ; files are served from .../daithome/documenti/opendata/
#     (HTTP 301 to https://dait.interno.gov.it/documenti/opendata/).
#   * GeoNames gazetteer dump for Italy (CC BY 4.0), used only for municipal
#     coordinates (weather instrument): https://download.geonames.org/export/dump/IT.zip
# =====================================================================

suppressPackageStartupMessages({
  library(curl)
  library(data.table)
})

root <- normalizePath("..")
raw  <- file.path(root, "data", "raw")
dir.create(raw, recursive = TRUE, showWarnings = FALSE)

ua   <- "Mozilla/5.0 (compatible; academic-research-script)"
base <- "https://elezionistorico.interno.gov.it/daithome/documenti/opendata/"

files <- c(
  # --- national referendums (by municipality) ---
  "referendum/referendum-20090621.zip",   # abrogative, electoral law (quorum failed)
  "referendum/referendum-20110612.zip",   # abrogative, water/nuclear (quorum met)
  "referendum/referendum-20160417.zip",   # abrogative, offshore drilling (quorum failed)
  "referendum/referendum-20161204.zip",   # constitutional (no quorum)
  "referendum/referendum-20200920.zip",   # constitutional, seat cut (no quorum)
  "referendum/referendum-20220612.zip",   # 5 abrogative, justice (quorum failed)
  "referendum/referendum-20250608.zip",   # 5 abrogative, labour + citizenship (quorum failed)
  "referendum/referendum-20260322.zip",   # constitutional, justice reform (no quorum)
  # --- municipal elections: concurrency and five-year cycle ---
  "comunali/comunali-20120506.zip",
  "comunali/comunali-20150531.zip",
  "comunali/comunali-20160605.zip",
  "comunali/comunali-20170611.zip",
  "comunali/comunali-20171105.zip",
  "comunali/comunali-20180610.zip",
  "comunali/comunali-20190526.zip",
  "comunali/comunali-20200920.zip",
  "comunali/comunali-20201025.zip",
  "comunali/comunali-20211003.zip",
  "comunali/comunali-20220612.zip",
  "comunali/comunali-20230514.zip",
  "comunali/comunali-20240609.zip",
  "comunali/comunali-20250525.zip",
  "comunali/comunali-20250608.zip",
  # --- general election 2018 (pre-treatment partisanship covariates) ---
  "camera/camera-20180304.zip"
)

log <- list()
for (f in files) {
  dest <- file.path(raw, "eligendo", f)
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(dest) || file.size(dest) < 1000) {
    h <- new_handle(useragent = ua, followlocation = TRUE)
    ok <- tryCatch({ curl_download(paste0(base, f), dest, handle = h); TRUE },
                   error = function(e) { message("FAILED: ", f, " -- ", conditionMessage(e)); FALSE })
    Sys.sleep(1)   # be gentle with the server
  } else ok <- TRUE
  log[[f]] <- data.table(file = f, ok = ok,
                         bytes = if (file.exists(dest)) file.size(dest) else NA_real_,
                         downloaded = format(Sys.time(), "%Y-%m-%d %H:%M"))
  message(sprintf("%-45s %s %10.0f bytes", f, ok, log[[f]]$bytes))
}

# --- GeoNames (municipal coordinates) ---
gdest <- file.path(raw, "geonames", "IT.zip")
dir.create(dirname(gdest), recursive = TRUE, showWarnings = FALSE)
if (!file.exists(gdest)) {
  curl_download("https://download.geonames.org/export/dump/IT.zip", gdest,
                handle = new_handle(useragent = ua, followlocation = TRUE))
}
log[["geonames"]] <- data.table(file = "geonames/IT.zip", ok = file.exists(gdest),
                                bytes = file.size(gdest),
                                downloaded = format(Sys.time(), "%Y-%m-%d %H:%M"))
fwrite(rbindlist(log), file.path(raw, "download_log.csv"))

# --- Extraction ---------------------------------------------------------
# Some ZIP member names contain accented characters in a legacy encoding, which
# breaks `unzip`. We read the archive with R's own zip reader where possible and
# fall back to a tiny Python helper (zipfile, isolated mode) that writes members
# under ASCII-sanitised names.
extract_dir <- file.path(raw, "eligendo", "extracted")
dir.create(extract_dir, showWarnings = FALSE)
py_helper <- file.path(root, "scripts", "helpers", "extract_zip.py")

for (f in c(files)) {
  z <- file.path(raw, "eligendo", f)
  if (!file.exists(z)) next
  out <- file.path(extract_dir, sub("\\.zip$", "", basename(f)))
  if (dir.exists(out) && length(list.files(out, recursive = TRUE)) > 0) next
  dir.create(out, showWarnings = FALSE)
  status <- system2("python3", c("-I", shQuote(py_helper), shQuote(z), shQuote(out)),
                    stdout = TRUE, stderr = TRUE)
  message(basename(f), ": ", paste(status, collapse = " | "))
}
message("Done. Extracted files:")
print(list.files(extract_dir, recursive = TRUE))

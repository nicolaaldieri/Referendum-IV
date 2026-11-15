# Read a data file stored inside a ZIP archive without unzipping it in the repo.
# The member is extracted to R's temporary folder (deleted when R closes), so it
# works the same on macOS, Windows and Linux and nothing unzipped is ever
# committed. Large raw text files in data/raw/ are stored as .zip for this reason.
#
# Usage (from scripts/):
#   source("helpers/read_zip.R")
#   pop22 <- read_zip("../data/raw/covariates/municipalities/POSAS_2022_it_Comuni.zip",
#                     skip = 1, colClasses = list(character = "Codice comune"))
#
# `member` defaults to the only file in the archive; extra arguments go to
# data.table::fread() (text files) or readxl::read_excel() (.xlsx/.xls).

read_zip <- function(zipfile, member = NULL, ...) {
  stopifnot(file.exists(zipfile))
  files <- utils::unzip(zipfile, list = TRUE)$Name
  files <- files[!grepl("^__MACOSX/|/$", files)]
  if (is.null(member)) {
    if (length(files) != 1L)
      stop("Archive has several files; choose one with `member`: ",
           paste(files, collapse = ", "))
    member <- files
  }
  exdir <- file.path(tempdir(), "read_zip", tools::file_path_sans_ext(basename(zipfile)))
  path  <- utils::unzip(zipfile, files = member, exdir = exdir, overwrite = TRUE)
  if (grepl("\\.xlsx?$", member, ignore.case = TRUE)) {
    readxl::read_excel(path, ...)
  } else {
    data.table::fread(path, ...)
  }
}

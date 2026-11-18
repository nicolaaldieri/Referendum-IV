# =====================================================================
#  01_check_raw_data.R -- where every raw data file comes from, and a check
#  that none of them has changed since it was downloaded
#
#  Run from scripts/:   Rscript 01_check_raw_data.R            (check, a few seconds)
#                       Rscript 01_check_raw_data.R --write    (only after adding a file)
#
#  WHAT IT DOES, IN PLAIN WORDS
#  data/raw/MANIFEST.csv lists every file in data/raw/ with:
#    - who publishes it and which dataset it is;
#    - the official web page it was downloaded from;
#    - how we stored it (exactly as published, or zipped by us);
#    - its "fingerprint" (SHA-256 checksum): a long code computed from the
#      file's contents. Changing even one character of the file changes the
#      fingerprint completely.
#  This script recomputes every fingerprint and reports any file that differs
#  from the manifest, is missing, or is not listed. Together with the manifest
#  it is the "access instructions" the course guidelines ask for: anyone can
#  download a file again from the listed page and check that it is the file
#  we used (for files we zipped, compare the file inside the ZIP).
#
#  --write  recomputes the size and fingerprint of every file, keeps the
#           sources already written, and adds new files with empty source
#           fields, to be filled in by hand before committing. Use it only
#           after adding or deliberately replacing a raw file.
#
#  INPUT : data/raw/ (every file), data/raw/MANIFEST.csv
#  OUTPUT: a report on screen; with --write, an updated data/raw/MANIFEST.csv
#  Needs the R packages data.table, digest and stringi.
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(digest)    # SHA-256 fingerprints
  library(stringi)   # file names with accents written the same way everywhere
})

root <- normalizePath("..")
raw  <- file.path(root, "data", "raw")
man_file <- file.path(raw, "MANIFEST.csv")
write_mode <- "--write" %in% commandArgs(trailingOnly = TRUE)

# Every file under data/raw/ except the manifest itself (hidden files such as
# .DS_Store are skipped by list.files)
files <- setdiff(list.files(raw, recursive = TRUE), "MANIFEST.csv")
nfc <- function(x) stri_trans_nfc(enc2utf8(x))
disk <- data.table(file = nfc(file.path("data", "raw", files)),
                   path = file.path(raw, files))
disk[, bytes := as.character(file.size(path))]
disk[, sha256 := vapply(path, digest, character(1), algo = "sha256", file = TRUE, USE.NAMES = FALSE)]

man <- if (file.exists(man_file)) fread(man_file, colClasses = "character", encoding = "UTF-8") else
  data.table(file = character(), bytes = character(), sha256 = character(), publisher = character(),
             dataset = character(), url = character(), stored = character(), added = character())
man[, file := nfc(file)]

if (write_mode) {
  # keep the sources already written; refresh size and fingerprint; add new files
  info <- setdiff(names(man), c("bytes", "sha256"))
  new <- merge(disk[, .(file, bytes, sha256)], man[, ..info], by = "file", all.x = TRUE)
  for (v in info) new[is.na(get(v)), (v) := ""]
  gone <- setdiff(man$file, disk$file)
  if (length(gone)) cat("No longer in data/raw/ and removed from the manifest:\n ", paste(gone, collapse = "\n  "), "\n")
  added <- setdiff(disk$file, man$file)
  if (length(added)) cat("New files added to the manifest (fill in their source):\n ", paste(added, collapse = "\n  "), "\n")
  setcolorder(new, c("file", "bytes", "sha256", "publisher", "dataset", "url", "stored", "added"))
  setorder(new, file)
  fwrite(new, man_file)
  cat("Manifest written:", nrow(new), "files\n")
  quit(save = "no")
}

# The check
chk <- merge(man[, .(file, bytes_man = bytes, sha_man = sha256)], disk[, .(file, bytes, sha256)],
             by = "file", all = TRUE)
chk[, status := fifelse(is.na(sha256), "MISSING",
                fifelse(is.na(sha_man), "NOT IN MANIFEST",
                fifelse(sha256 == sha_man & bytes == bytes_man, "ok", "CHANGED")))]
cat(sprintf("Raw data check: %d files in the manifest, %d on disk\n", nrow(man), nrow(disk)))
print(chk[, .N, by = status])
bad <- chk[status != "ok"]
if (nrow(bad)) {
  cat("\nFiles to look at:\n")
  print(bad[, .(status, file)])
  quit(save = "no", status = 1)
}
cat("Every raw file is exactly as listed in data/raw/MANIFEST.csv.\n")

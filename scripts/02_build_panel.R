# =====================================================================
#  02_build_panel.R -- builds the dataset used by every later script
#
#  Run from scripts/:   Rscript 02_build_panel.R      (about one minute)
#
#  WHAT THIS SCRIPT DOES, IN PLAIN WORDS
#  The Ministry of the Interior publishes one file per election, each in its
#  own format and without municipality codes. This script reads them all and
#  produces ONE table (the "panel") with one row per
#        municipality  x  referendum  x  question
#  holding the referendum result (electors, voters, YES, NO, blank), whether
#  a local election was held there on the same day, and background
#  characteristics of the municipality.
#
#  THE STEPS
#   1. Read the eight referendums (2009 to 2026).
#   2. Read the local elections (municipal 2009-2025, provincial 2009).
#   3. Build the official ISTAT list of municipalities, to attach codes.
#   4. Give every municipality one id that is stable across years.
#   5. Mark where a local election fell on referendum day ("concurrency").
#   6. Add background characteristics (population, income, education, ...).
#   7. Put everything together and compute the outcome variables.
#   8. Write the codebook and the log of checks.
#
#  WORDS USED BELOW
#   key          the id of a municipality: REGION|PROVINCE|NAME, in capitals
#                without accents or spaces (e.g. VENETO|VERONA|NEGRAR)
#   ISTAT code   the official six-digit municipality code (e.g. 023052)
#   concurrent   a local election was held in the municipality on the day of
#                the referendum
#   first round / runoff   mayoral elections can have two rounds; the runoff
#                (ballottaggio) is held two weeks later in larger towns
#   quorum       an abrogative referendum is valid only if more than half of
#                the electors vote; constitutional referendums have no quorum
#   balanced     the municipality appears in all six referendums 2016-2026
#
#  HOW TO READ THE CODE
#   Lines starting with # are comments for humans; R ignores them.
#   `x <- ...` stores a result under the name x.
#   `name <- function(...) {...}` defines a reusable step.
#   `vlog(...)` writes one line to the log of checks
#   (output/tables/data_verification.csv), which is how we know it worked.
#
#  INPUT : data/raw/ (referendum, municipal, provincial, european, covariates)
#          data/processed/special_statute_comunali_20200920.csv
#            (built by 00_special_statute_2020.py)
#  OUTPUT: data/processed/panel.csv.gz            the analysis panel, all regions;
#                                                 main sample: ordinary == 1 & balanced == 1
#          data/processed/panel_codebook.csv      what each panel variable means
#          data/processed/referendum_long.csv.gz  referendum results as read
#          data/processed/local_elections.csv.gz  one row per municipality and round
#          output/tables/data_verification.csv    row counts, match rates, checks
# =====================================================================

# Packages: data.table (fast tables), readxl (Excel files), stringi (text).
suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
  library(stringi)
})
source("helpers/read_zip.R")      # read_zip(): reads a file stored inside a ZIP

# Folders. Paths are relative to scripts/, so the script runs on any computer.
root <- normalizePath("..")
raw  <- file.path(root, "data", "raw")
proc <- file.path(root, "data", "processed")
tabs <- file.path(root, "output", "tables")
dir.create(proc, recursive = TRUE, showWarnings = FALSE)
dir.create(tabs, recursive = TRUE, showWarnings = FALSE)

# The log of checks: every vlog() call adds one line (what was checked, the result).
verif <- list()
vlog  <- function(item, value, note = "") {
  verif[[length(verif) + 1]] <<- data.table(item = item, value = as.character(value), note = note)
}

# ---------------------------------------------------------------------
# Tools used throughout: cleaning names and numbers
# ---------------------------------------------------------------------
# The same municipality is written differently across files ("Forli'", "FORLÌ",
# "Forli"). nkey() reduces a name to capital letters only, so they all become
# "FORLI" and can be compared.
nkey <- function(x) {
  x <- stri_trans_general(as.character(x), "Latin-ASCII")
  x <- toupper(x)
  gsub("[^A-Z]", "", x)
}
# Provinces and regions with more than one official spelling: map them to one.
prov_alias <- c(
  "REGGIONELLEMILIA" = "REGGIOEMILIA", "REGGIODICALABRIA" = "REGGIOCALABRIA",
  "MONZAEBRIANZA" = "MONZAEDELLABRIANZA", "MONZA" = "MONZAEDELLABRIANZA",
  "PESAROURBINO" = "PESAROEURBINO", "FORLI" = "FORLICESENA",
  "BOLZANOBOZEN" = "BOLZANO", "VALLEDAOSTAVALLEEDAOSTE" = "VALLEDAOSTA",
  "AOSTA" = "VALLEDAOSTA"
)
pkey <- function(x) { k <- nkey(x); ifelse(k %in% names(prov_alias), prov_alias[k], k) }
reg_alias <- c("VALLEDAOSTAVALLEEDAOSTE" = "VALLEDAOSTA", "TRENTINOALTOADIGESUDTIROL" = "TRENTINOALTOADIGE",
               "FRIULIVENEZIAGIULIA" = "FRIULIVENEZIAGIULIA")
rkey <- function(x) { k <- nkey(x); ifelse(k %in% names(reg_alias), reg_alias[k], k) }

# The 15 ordinary-statute regions: our main sample. The five special-statute regions
# (Valle d'Aosta, Trentino-Alto Adige, Friuli-Venezia Giulia, Sicily, Sardinia) run
# their own municipal elections and are only partly covered by the Ministry's files.
ordinary <- c("PIEMONTE", "LOMBARDIA", "VENETO", "LIGURIA", "EMILIAROMAGNA", "TOSCANA",
              "UMBRIA", "MARCHE", "LAZIO", "ABRUZZO", "MOLISE", "CAMPANIA", "PUGLIA",
              "BASILICATA", "CALABRIA")
macro_of <- c(PIEMONTE = "North", LOMBARDIA = "North", VENETO = "North", LIGURIA = "North",
              EMILIAROMAGNA = "North", TOSCANA = "Centre", UMBRIA = "Centre", MARCHE = "Centre",
              LAZIO = "Centre", ABRUZZO = "South", MOLISE = "South", CAMPANIA = "South",
              PUGLIA = "South", BASILICATA = "South", CALABRIA = "South",
              VALLEDAOSTA = "North", TRENTINOALTOADIGE = "North", FRIULIVENEZIAGIULIA = "North",
              SICILIA = "South", SARDEGNA = "South")
# regions that also elected their regional council on 20-21 September 2020
regional_2020 <- c("VENETO", "LIGURIA", "TOSCANA", "MARCHE", "CAMPANIA", "PUGLIA", "VALLEDAOSTA")

# num() turns text such as "1.234" or " 56 " into a number.
# rd() reads a Ministry text file (semicolon-separated, Latin-1 accents); rdz() does the
# same for a file stored inside a ZIP. Everything is read as text first, so that
# nothing is silently converted, and numbers are extracted with num().
num <- function(x) suppressWarnings(as.numeric(gsub("[^0-9.-]", "", as.character(x))))
rd  <- function(...) fread(..., sep = ";", encoding = "Latin-1", colClasses = "character", quote = "\"")
rdz <- function(zip, member = NULL) read_zip(zip, member, sep = ";", encoding = "Latin-1",
                                             colClasses = "character", quote = "\"", fill = TRUE)

# ---------------------------------------------------------------------
# 1. Referendums
# ---------------------------------------------------------------------
# Each referendum is brought to the same shape: one row per municipality and
# question, with electors, voters, YES, NO and blank ballots. The Ministry
# changed file format three times, so there are three readers:
#   2009-2020  one text file per referendum
#   2022       one CSV file per question
#   2025-2026  one Excel file (we use the municipality-level sheet, "LivComune")
# ref_id names the referendum: 2016A is April 2016, 2016D is December 2016.
ref_dir <- file.path(raw, "referendum")
shape_txt_ref <- function(d, ref_id, date, quorum, kind) {
  data.table(ref_id = ref_id, date = as.IDate(date), quorum = quorum, kind = kind,
             q = as.integer(num(d$NUM_REFERENDUM)), question = d$QUESITO,
             regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
             electors = num(d$ELETTORI), voters = num(d$VOTANTI),
             yes = num(d$NUMVOTISI), no = num(d$NUMVOTINO), blank = num(d$SCHEDE_BIANCHE),
             invalid_rep = NA_real_)
}
read_txt_ref <- function(file, ...) shape_txt_ref(rd(file.path(ref_dir, file)), ...)

refs <- list()
refs[["2009"]]  <- read_txt_ref("referendum-20090621.txt", "2009", "2009-06-21", TRUE, "abrogative")
refs[["2011"]]  <- shape_txt_ref(rdz(file.path(ref_dir, "referendum-20110612.zip")),
                                 "2011", "2011-06-12", TRUE, "abrogative")
refs[["2016A"]] <- read_txt_ref("referendum-20160417.txt", "2016A", "2016-04-17", TRUE, "abrogative")
refs[["2016D"]] <- read_txt_ref("referendum-20161204.txt", "2016D", "2016-12-04", FALSE, "constitutional")
refs[["2020"]]  <- read_txt_ref("referendum-20200920.txt", "2020", "2020-09-20", FALSE, "constitutional")

# 2022: one csv per question
q22 <- rbindlist(lapply(1:5, function(k) {
  d <- fread(file.path(ref_dir, "referendum-20220612",
                       sprintf("12062022_ReferendumItalia_ Scrutini_quesito%d.csv", k)),
             sep = ";", encoding = "Latin-1", colClasses = "character")
  data.table(ref_id = "2022", date = as.IDate("2022-06-12"), quorum = TRUE, kind = "abrogative",
             q = as.integer(num(d$NUM_REFERENDUM)), question = NA_character_,
             regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
             electors = num(d$ELETTORI), voters = num(d$VOTANTI),
             yes = num(d$VOTI_SI), no = num(d$VOTI_NO), blank = num(d$SCHEDE_BIANCHE),
             invalid_rep = num(d$SCHEDE_NULLE) + num(d$SCHEDE_CONTESTATE))
}))
q22_text <- c("Repeal of the Severino law (ineligibility after convictions)",
              "Limits to pre-trial detention",
              "Separation of magistrates' functions (no switching between judging and prosecuting)",
              "Lawyers' vote in judicial councils' evaluations",
              "Abolition of signature lists for CSM candidacies")
q22[, question := q22_text[q]]
refs[["2022"]] <- q22

# 2025: xlsx, municipality level (the polling-station files are not used)
d <- as.data.table(read_excel(file.path(ref_dir, "referendum-20250608", "OPENDATA_LivComune.xlsx")))
refs[["2025"]] <- data.table(ref_id = "2025", date = as.IDate("2025-06-08"), quorum = TRUE,
                             kind = "abrogative", q = as.integer(d$NUMQUESITO),
                             question = d$QUESITOREFERENDUM,
                             regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                             electors = num(d$ELETTORITOT), voters = num(d$VOTANTITOT),
                             yes = num(d$VOTIVALIDI_SI), no = num(d$VOTIVALIDI) - num(d$VOTIVALIDI_SI),
                             blank = num(d$SKBIANCHE),
                             invalid_rep = num(d$VOTANTITOT) - num(d$VOTIVALIDI) - num(d$SKBIANCHE))
# 2026: xlsx with three title rows, municipality level
d <- as.data.table(read_excel(file.path(ref_dir, "referendum-20260322",
                                        "Referendum2026_OpenData_LivComune.xlsx"), skip = 3))
refs[["2026"]] <- data.table(ref_id = "2026", date = as.IDate("2026-03-22"), quorum = FALSE,
                             kind = "constitutional", q = 1L,
                             question = "Justice reform (ordinamento giurisdizionale)",
                             regione = d$REG, provincia = d$PROV, comune = d$COM,
                             electors = num(d$ELETTORITOTALI), voters = num(d$NUMVOTANTITOTALI),
                             yes = num(d$VOTISI), no = num(d$VOTIVALIDI) - num(d$VOTISI),
                             blank = num(d$SKBIANCHE),
                             invalid_rep = num(d$NUMVOTANTITOTALI) - num(d$VOTIVALIDI) - num(d$SKBIANCHE))

# Stack the eight referendums into one table and build the municipality key.
# Invalid ballots are not always reported: where missing, they are what is left
# after YES, NO and blank ballots are taken from the number of voters.
ref <- rbindlist(refs, use.names = TRUE)
ref <- ref[!is.na(comune) & comune != ""]
ref[, invalid := ifelse(is.na(invalid_rep), voters - yes - no - blank, invalid_rep)]
ref[, `:=`(rk = rkey(regione), pk = pkey(provincia), ck = nkey(comune))]
ref[, key := paste(rk, pk, ck, sep = "|")]
ref[, rc_key := paste(rk, ck, sep = "|")]

# Checks: no municipality appears twice in a referendum; national totals; the
# ballots add up to the voters. All go to the log.
dups <- ref[, .N, by = .(ref_id, q, key)][N > 1]
vlog("Duplicate municipality keys within referendum-question", nrow(dups))
if (nrow(dups)) print(dups)

for (r in unique(ref$ref_id)) {
  x <- ref[ref_id == r]
  q1 <- min(x$q)
  vlog(sprintf("Referendum %s: rows / municipalities / questions", r),
       sprintf("%d / %d / %d", nrow(x), uniqueN(x$key), uniqueN(x$q)))
  vlog(sprintf("Referendum %s: electors (Italy, first question)", r),
       format(sum(x[q == q1]$electors, na.rm = TRUE), big.mark = ","))
  vlog(sprintf("Referendum %s: turnout %% (Italy, first question)", r),
       round(100 * sum(x[q == q1]$voters, na.rm = TRUE) / sum(x[q == q1]$electors, na.rm = TRUE), 2))
  vlog(sprintf("Referendum %s: YES %% of valid votes (Italy, first question)", r),
       round(100 * sum(x[q == q1]$yes, na.rm = TRUE) / sum(x[q == q1, yes + no], na.rm = TRUE), 2))
  vlog(sprintf("Referendum %s: rows with voters != yes+no+blank+invalid", r),
       sum(abs(x$voters - x$yes - x$no - x$blank - x$invalid) > 0.5, na.rm = TRUE))
  vlog(sprintf("Referendum %s: rows with negative invalid or voters > electors", r),
       sum(x$invalid < 0 | x$voters > x$electors, na.rm = TRUE))
}
fwrite(ref[, .(ref_id, date, quorum, kind, q, question, regione, provincia, comune, key,
               electors, voters, yes, no, blank, invalid)],
       file.path(proc, "referendum_long.csv.gz"))

# ---------------------------------------------------------------------
# 2. Local elections: municipal first rounds and runoffs, provincial 2009
# ---------------------------------------------------------------------
# We need local elections for three things:
#   - which municipalities voted locally ON referendum day (our instrument);
#   - how many people voted in that local election, to compare with the
#     referendum voters (ballot refusal, a net shortfall: see 04_main.R);
#   - in which year each municipality normally votes (its five-year cycle).
# The raw files have one row per candidate or list; summarise_race() reduces
# them to one row per municipality and round, with the number of mayoral
# candidates (n_cand) and the winner's margin over the runner-up (margin).
mun_dir <- file.path(raw, "municipal")
summarise_race <- function(dt) {
  cand <- unique(dt[, .(regione, provincia, comune, turno, cand, vcand)])
  cand <- cand[, .(vcand = max(vcand, na.rm = TRUE)), by = .(regione, provincia, comune, turno, cand)]
  race <- cand[order(-vcand), .(n_cand = .N,
                                v1 = vcand[1], v2 = if (.N > 1) vcand[2] else 0,
                                vtot = sum(vcand)),
               by = .(regione, provincia, comune, turno)]
  tot  <- unique(dt[, .(regione, provincia, comune, turno, m_electors, m_voters)])
  tot  <- tot[, .(m_electors = max(m_electors, na.rm = TRUE), m_voters = max(m_voters, na.rm = TRUE)),
              by = .(regione, provincia, comune, turno)]
  out <- merge(tot, race, by = c("regione", "provincia", "comune", "turno"), all.x = TRUE)
  out[, margin := ifelse(vtot > 0, (v1 - v2) / vtot, NA_real_)]
  out
}
ymd <- function(f) sprintf("%s-%s-%s", substr(f, 1, 4), substr(f, 5, 6), substr(f, 7, 8))
read_txt_com <- function(f) {
  d <- rd(file.path(mun_dir, sprintf("comunali-%s.txt", f)))
  setnames(d, toupper(names(d)))
  dt <- data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                   turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORI),
                   m_voters = num(d$VOTANTI), cand = paste(d$COGNOME, d$NOME),
                   vcand = num(d$VOTI_CANDIDATO))
  out <- summarise_race(dt); out[, date := as.IDate(ymd(f))]; out
}

# Text files 2009-2020 share one format; later years each need their own lines.
coms <- list()
for (f in c("20090607", "20120506", "20150531", "20160605", "20170611", "20180610", "20190526",
            "20200920", "20201025")) coms[[f]] <- read_txt_com(f)
# June 2009: the first round was on 6-7 June, the runoffs on 21-22 June (referendum day)
coms[["20090607"]][turno == 2L, date := as.IDate("2009-06-21")]

# 2021 (different column names)
d <- rd(file.path(mun_dir, "comunali-20211003.txt")); setnames(d, toupper(names(d)))
coms[["20211003"]] <- summarise_race(data.table(
  regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE, turno = as.integer(num(d$TURNO)),
  m_electors = num(d$ELETTORITOT), m_voters = num(d$VOTANTITOT),
  cand = paste(d$COGNOME, d$NOME), vcand = num(d$VOTICANDIDSINDACO)))[, date := as.IDate("2021-10-03")]
# 2022 first round = referendum day; runoffs on 26 June 2022 (not concurrent)
d <- as.data.table(read_excel(file.path(mun_dir, "comunali-20220612", "Scrutini Primo Turno.xlsx")))
coms[["20220612"]] <- summarise_race(data.table(
  regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE, turno = 1L,
  m_electors = num(d$ELETTORITOTALI), m_voters = num(d$VOTANTITOTALI),
  cand = paste(d$NUMCANDIDATO, d$COGNOME, d$NOME), vcand = num(d$VOTICAND)))[, date := as.IDate("2022-06-12")]
d <- as.data.table(read_excel(file.path(mun_dir, "comunali-20220612", "Scrutini Secondo Turno.xlsx")))
setnames(d, toupper(names(d)))
coms[["20220626"]] <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                        turno = 2L, m_electors = num(d$ELETTORITOTALI),
                                        m_voters = num(d$VOTANTITOTALI)))[, date := as.IDate("2022-06-26")]
# 2023 and 2024 (only membership and turnout are needed)
d <- as.data.table(read_excel(file.path(mun_dir, "comunali-20230514.xlsx"))); setnames(d, toupper(names(d)))
coms[["20230514"]] <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                        turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORITOT),
                                        m_voters = num(d$VOTANTITOT)))[, date := as.IDate("2023-05-14")]
d <- fread(file.path(mun_dir, "comunali-20240609", "scrutini.csv"), sep = ";",
           encoding = "Latin-1", colClasses = "character")
coms[["20240609"]] <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                        turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORI),
                                        m_voters = num(d$NUMVOTANTITOTALI)))[, date := as.IDate("2024-06-09")]
# 2025: first round 25 May (TURNO 1), runoffs 8 June = referendum day (TURNO 2);
# Sardinian first rounds on 8 June are in a separate file.
d <- as.data.table(read_excel(file.path(mun_dir, "comunali-20250525", "OPENDATA_Scrutini.xlsx")))
coms[["20250525"]] <- data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                 turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORITOT),
                                 m_voters = num(d$VOTANTITOT))[
                                   , date := fifelse(turno == 2L, as.IDate("2025-06-08"), as.IDate("2025-05-25"))]
d <- as.data.table(read_excel(file.path(mun_dir, "comunali-20250608", "OPENDATA_Scrutini_LivComune.xlsx")))
coms[["20250608"]] <- data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                 turno = 1L, m_electors = num(d$ELETTORITOTALI),
                                 m_voters = num(d$VOTANTITOTALI))[, date := as.IDate("2025-06-08")]

com <- rbindlist(coms, use.names = TRUE, fill = TRUE)
com[, type := "municipal"]

# Provincial elections of June 2009: runoffs on 21-22 June (referendum day), in 22
# provinces. A large municipality is split across several electoral colleges, so its
# pieces are added up.
d <- rdz(file.path(raw, "provincial", "provinciali-20090607.zip"), "provinciali-20090607.txt")
pv <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, collegio = d$COLLEGIO,
                        comune = d$COMUNE, turno = as.integer(num(d$TURNO)),
                        m_electors = num(d$ELETTORI), m_voters = num(d$VOTANTI)))
pv <- pv[!is.na(turno) & !is.na(m_electors),
         .(m_electors = max(m_electors), m_voters = max(m_voters)),
         by = .(regione, provincia, collegio, comune, turno)]
pv <- pv[, .(m_electors = sum(m_electors), m_voters = sum(m_voters)),
         by = .(regione, provincia, comune, turno)]
pv[, `:=`(date = fifelse(turno == 2L, as.IDate("2009-06-21"), as.IDate("2009-06-07")), type = "provincial")]

# One table with all local elections, and the same municipality key as above.
com <- rbindlist(list(com, pv), use.names = TRUE, fill = TRUE)
com[, `:=`(rk = rkey(regione), pk = pkey(provincia), ck = nkey(comune))]
com[, key := paste(rk, pk, ck, sep = "|")]
com[, rc_key := paste(rk, ck, sep = "|")]
com[, m_turnout := m_voters / m_electors]
fwrite(com[, .(type, date, turno, regione, provincia, comune, key, m_electors, m_voters, m_turnout,
               n_cand, margin)], file.path(proc, "local_elections.csv.gz"))
for (dd in sort(unique(paste(com$date, com$type)))) {
  x <- com[paste(date, type) == dd]
  vlog(sprintf("Local elections %s: municipalities (rounds)", dd),
       sprintf("%d (%s)", uniqueN(x$key), paste(sort(unique(x$turno)), collapse = ",")),
       sprintf("ordinary-statute: %d", uniqueN(x[rk %in% ordinary]$key)))
}

# ---------------------------------------------------------------------
# 3. ISTAT codes: reference list of municipalities
# ---------------------------------------------------------------------
# The Ministry's files have names but no codes; ISTAT's data (population, income,
# education) have codes. To join them we build ISTAT's own list of municipalities
# (name, province, region, code) from two ISTAT sources: the list of 31 December
# 2021 (in the altitude file) and the boundaries of 1 January 2020. A name is then
# matched to a code in three attempts, from strictest to loosest:
#   a. same region, province and name; or same region and name if unique;
#   b. one name is the beginning of the other and only one municipality in the
#      region fits (bilingual names such as "Appiano ... / Eppan ...");
#   c. the name differs by a single letter from exactly one municipality in the
#      same province (some files drop accented letters: "FNIS" for Fenis).
# The attempt that succeeded is recorded and reported in the log.
td <- tempfile(); dir.create(td)
bnd <- file.path(raw, "covariates", "boundaries", "Limiti01012020_g.zip")
unzip(bnd, exdir = td, junkpaths = TRUE,
      files = c("Limiti01012020_g/Reg01012020_g/Reg01012020_g_WGS84.dbf",
                "Limiti01012020_g/ProvCM01012020_g/ProvCM01012020_g_WGS84.dbf",
                "Limiti01012020_g/Com01012020_g/Com01012020_g_WGS84.dbf"))
rdbf <- function(f) {
  x <- as.data.table(foreign::read.dbf(file.path(td, f), as.is = TRUE))
  for (v in names(x)) if (is.character(x[[v]])) Encoding(x[[v]]) <- "UTF-8"
  x
}
regs  <- rdbf("Reg01012020_g_WGS84.dbf")[, .(COD_REG, reg_name = DEN_REG)]
provs <- rdbf("ProvCM01012020_g_WGS84.dbf")[, .(COD_UTS, prov_name = DEN_UTS, sigla = SIGLA)]
com20 <- rdbf("Com01012020_g_WGS84.dbf")[, .(istat = PRO_COM_T, COD_REG, COD_UTS, comune = COMUNE,
                                              comune_a = COMUNE_A, list = "2020-01-01")]
alt <- as.data.table(read_excel(file.path(raw, "covariates", "geography",
                                          "Altimetria_Comuni-al-31_12_2021.xlsx"), skip = 1,
                                col_types = "text"))
alt <- alt[!is.na(PRO_COM)]
alt[, istat := sprintf("%06d", as.integer(PRO_COM))]
geo <- alt[, .(istat, area_km2 = as.numeric(AREA_KMQ), altitude = as.numeric(`ALT CENTR MUN`))]
com21 <- alt[, .(istat, COD_REG = as.integer(COD_REG), COD_UTS = as.integer(COD_UTS), comune = COMUNE,
                 comune_a = COMUNE_A, list = "2021-12-31")]
# 31 December 2021 list first, then municipalities that existed only on 1 January 2020
ilist <- rbind(com21, com20[!istat %in% com21$istat])
ilist <- merge(merge(ilist, regs, by = "COD_REG", all.x = TRUE), provs, by = "COD_UTS", all.x = TRUE)
# a municipality can be listed under several spellings (bilingual names)
alt_names <- function(a, b) {
  out <- list(a, sub("/.*$", "", a), sub("^.*/", "", a), sub(" - .*$", "", a), b)
  unique(Filter(function(z) !is.na(z) && nzchar(z), out))
}
iref <- ilist[, .(name = unlist(alt_names(comune, comune_a))), by = .(istat, reg_name, prov_name, list)]
iref[, `:=`(key = paste(rkey(reg_name), pkey(prov_name), nkey(name), sep = "|"),
            rc_key = paste(rkey(reg_name), nkey(name), sep = "|"))]
iref[, `:=`(rkk = rkey(reg_name), nk = nkey(name))]
iref <- iref[order(list == "2020-01-01")]             # prefer the 2021 list on ties
iref_k  <- iref[!duplicated(key)]
rc_n    <- iref[, .(n = uniqueN(istat)), by = rc_key]
iref_rc <- iref[rc_key %in% rc_n[n == 1]$rc_key][!duplicated(rc_key)]
# spellings that differ between the Ministry and ISTAT
name_alias <- c("CALABRIA|IONADI" = "CALABRIA|JONADI")
istat_of <- function(key, rc_key) {
  rc_key <- ifelse(rc_key %in% names(name_alias), name_alias[rc_key], rc_key)
  out <- iref_k$istat[match(key, iref_k$key)]
  miss <- is.na(out)
  out[miss] <- iref_rc$istat[match(rc_key[miss], iref_rc$rc_key)]
  out
}
# Last resort for bilingual or extended names (e.g. "APPIANO ... / EPPAN ...", "Casorzo
# Monferrato"): one name is the beginning of the other, and only one ISTAT municipality
# in the region qualifies.
istat_prefix <- function(rk, ck) {
  vapply(seq_along(ck), function(i) {
    cand <- iref[rkk == rk[i] & nchar(nk) >= 6]
    u <- unique(cand[startsWith(ck[i], nk) | startsWith(nk, ck[i])]$istat)
    if (nchar(ck[i]) >= 6 && length(u) == 1) u else NA_character_
  }, character(1))
}
# Some files lose accented letters ("FNIS" for Fenis): accept a name one edit away from
# exactly one ISTAT municipality of the same region and province.
iref[, pkk := pkey(prov_name)]
istat_fuzzy <- function(rk, pk, ck) {
  vapply(seq_along(ck), function(i) {
    cand <- iref[rkk == rk[i] & pkk == pk[i]]
    if (!nrow(cand) || nchar(ck[i]) < 4) return(NA_character_)
    u <- unique(cand[as.vector(adist(ck[i], nk)) == 1]$istat)
    if (length(u) == 1) u else NA_character_
  }, character(1))
}
# attach a code to a table of municipalities with columns rk, pk, ck, key, rc_key
attach_istat <- function(u) {
  u <- copy(u)
  u[, istat := istat_of(key, rc_key)]
  u[, how := fifelse(is.na(istat), NA_character_, "name")]
  u[is.na(istat), istat := istat_prefix(rk, ck)]
  u[!is.na(istat) & is.na(how), how := "prefix"]
  u[is.na(istat), istat := istat_fuzzy(rk, pk, ck)]
  u[!is.na(istat) & is.na(how), how := "one edit"]
  u
}

# ---------------------------------------------------------------------
# 4. Municipality ids: the June 2022 referendum list as reference
# ---------------------------------------------------------------------
# To follow a municipality over time it needs the same id in every year. We take
# the list of the June 2022 referendum as the reference and map every other
# file onto it. match_keys() does this by name: first region|province|name,
# then region|name when that is unique in the region (provinces changed).
match_keys <- function(k, rck, target) {
  out <- ifelse(k %in% target$key, k, NA_character_)
  uniq_rc <- target[, .N, by = rc_key][N == 1]$rc_key
  miss <- is.na(out) & rck %in% uniq_rc
  out[miss] <- target$key[match(rck[miss], target$rc_key)]
  out
}
# ISTAT code of every municipality name that appears in any referendum file
own <- attach_istat(unique(ref[, .(key, rc_key, rk, pk, ck)]))
vlog("Municipality names in referendum files: matched to ISTAT by name / prefix / one edit / not matched",
     sprintf("%d / %d / %d / %d", sum(own$how == "name", na.rm = TRUE), sum(own$how == "prefix", na.rm = TRUE),
             sum(own$how == "one edit", na.rm = TRUE), sum(is.na(own$istat))),
     paste("one edit:", paste(head(own[how == "one edit"]$key, 12), collapse = "; ")))
ref[, key_own := key]                                  # id within the referendum's own file
ref[, istat_own := own$istat[match(key, own$key)]]

# tg_all: the reference list (June 2022), one row per municipality, with its ISTAT code.
tg_all <- unique(ref[ref_id == "2022", .(key, rc_key, rk, pk, ck, comune, istat = istat_own)])
tg_all[, how := own$how[match(key, own$key)]]
# a code reached through a prefix must not collide with another 2022 municipality
dupc <- tg_all[!is.na(istat)][duplicated(istat)]$istat
tg_all[istat %in% dupc & how != "name", istat := NA_character_]
vlog("ISTAT code attached: municipalities of the 2022 list",
     sprintf("%d of %d", sum(!is.na(tg_all$istat)), nrow(tg_all)),
     sprintf("ordinary-statute: %d of %d", sum(!is.na(tg_all[rk %in% ordinary]$istat)),
             sum(tg_all$rk %in% ordinary)))
vlog("... of which by unique name prefix (bilingual or extended names)",
     sum(tg_all$how == "prefix" & !is.na(tg_all$istat), na.rm = TRUE),
     paste(head(tg_all[how == "prefix" & !is.na(istat) & rk %in% ordinary]$comune, 10), collapse = "; "))
vlog("ISTAT codes attached to more than one 2022 municipality", sum(duplicated(na.omit(tg_all$istat))))
if (any(is.na(tg_all$istat)))
  message("No ISTAT code: ", paste(head(tg_all[is.na(istat)]$key, 30), collapse = "; "))

# id in the 2022 list: by name first
ref[, key22 := match_keys(key, rc_key, tg_all)]
n_name <- uniqueN(ref[!is.na(key22), .(ref_id, key_own)])
# then through the ISTAT code, for names written differently across years (renamings,
# bilingual names). A merger keeps the code of the absorbing municipality but enlarges it,
# so a link is accepted only if it is one-to-one within the referendum and the electorate
# is not more than 10% smaller on the pre-merger side (before 2022: at least 90% of the
# 2022 electorate; after 2022: at most 110%). Ordinary population change is allowed up to
# 25% (20% for a decline after 2022).
ti  <- tg_all[!is.na(istat)][!duplicated(istat)]
e22 <- ref[ref_id == "2022" & q == 1, .(k22 = key, e22 = electors)]
cand <- ref[is.na(key22) & !is.na(istat_own),
            .(e = electors[which.min(q)], istat_own = istat_own[1], rk = rk[1], comune = comune[1],
              before = date[1] < as.IDate("2022-06-12")),
            by = .(ref_id, key_own)]
cand[, k22 := ti$key[match(istat_own, ti$istat)]]
cand <- merge(cand[!is.na(k22)], e22, by = "k22")
cand <- cand[(before & e / e22 > 0.90 & e / e22 < 1.25) | (!before & e / e22 > 0.80 & e / e22 < 1.10)]
taken <- unique(ref[!is.na(key22), .(ref_id, k22 = key22)])
cand <- cand[!taken, on = .(ref_id, k22)]
cand <- cand[, if (.N == 1) .SD, by = .(ref_id, k22)]
ref[cand, key22 := i.k22, on = .(ref_id, key_own)]
vlog("Municipality-referendum pairs linked to the 2022 list: by name / added through the ISTAT code",
     sprintf("%d / %d", n_name, nrow(cand)),
     sprintf("ordinary-statute, through ISTAT: %d (%s)", sum(cand$rk %in% ordinary),
             paste(head(unique(cand[rk %in% ordinary]$comune), 15), collapse = "; ")))
com[, key22 := match_keys(key, rc_key, tg_all)]
ref_target <- function(r) unique(ref[ref_id == r, .(key, rc_key)])

# ---------------------------------------------------------------------
# 5. Concurrency: local election held on referendum day
# ---------------------------------------------------------------------
# The four referendums that shared their day with a local election:
#   21-22 June 2009   municipal and provincial RUNOFFS      (quorum)
#   20-21 Sept 2020   municipal first round                 (no quorum)
#   12 June 2022      municipal first round                 (quorum)
#   8-9 June 2025     municipal runoffs                     (quorum)
# For each we keep the municipalities concerned and the number of people who
# voted in the local election (local_voters). In 2009 a municipality could have
# both a municipal and a provincial runoff: we keep both counts and use the
# larger as the number of people who came to vote.
conc_rows <- list(
  "2009" = com[date == as.IDate("2009-06-21") & turno == 2L],
  "2020" = com[date == as.IDate("2020-09-20") & turno == 1L],
  "2022" = com[date == as.IDate("2022-06-12") & turno == 1L],
  "2025" = com[date == as.IDate("2025-06-08")]
)
conc <- rbindlist(lapply(names(conc_rows), function(r) {
  x <- copy(conc_rows[[r]])
  x[, kown := match_keys(key, rc_key, ref_target(r))]   # the referendum file of the same day
  vlog(sprintf("Concurrency %s: local-election municipalities matched to that referendum's file", r),
       sprintf("%d of %d", uniqueN(x[!is.na(kown)]$key), uniqueN(x$key)),
       sprintf("ordinary-statute matched: %d of %d",
               uniqueN(x[!is.na(kown) & rk %in% ordinary]$key), uniqueN(x[rk %in% ordinary]$key)))
  if (any(is.na(x$kown))) message("Unmatched (", r, "): ",
                                   paste(head(unique(x$key[is.na(x$kown)]), 20), collapse = "; "))
  x <- x[!is.na(kown)]
  x[, ctype := fifelse(type == "provincial", "provincial runoff",
                       fifelse(turno == 2L, "municipal runoff", "municipal first round"))]
  # one row per municipality: keep both counts when a municipal and a provincial runoff coincide
  x[, .(ref_id = r, concurrent = 1L,
        conc_type = paste(sort(unique(ctype)), collapse = " + "),
        local_voters_mun  = if (any(type == "municipal"))  m_voters[type == "municipal"][1]  else NA_real_,
        local_voters_prov = if (any(type == "provincial")) m_voters[type == "provincial"][1] else NA_real_,
        local_electors = max(m_electors),
        n_cand = n_cand[type == "municipal"][1], margin = margin[type == "municipal"][1]),
    by = .(key_own = kown)]
}))
# people who voted in at least one local election: at least the larger of the two counts
conc[, local_voters := pmax(local_voters_mun, local_voters_prov, na.rm = TRUE)]

# Special-statute regions, 20-21 September 2020. The Ministry's file does not cover
# them; the list comes from official regional sources (00_special_statute_2020.py).
# Only the fact that they voted is known, not the number of local voters.
ss <- fread(file.path(proc, "special_statute_comunali_20200920.csv"), colClasses = "character")
ss <- ss[voted_20200920 == "1"]
r20 <- unique(ref[ref_id == "2020" & !is.na(istat_own), .(key_own, istat_own)])
ss[, kown := r20$key_own[match(pro_com_t, r20$istat_own)]]
vlog("Special-statute municipalities voting on 20-21 Sep 2020 matched to the 2020 referendum file",
     sprintf("%d of %d", sum(!is.na(ss$kown)), nrow(ss)))
if (any(is.na(ss$kown))) message("Special-statute unmatched: ",
                                 paste(ss[is.na(kown)]$comune_istat, collapse = "; "))
conc <- rbind(conc, data.table(key_own = ss[!is.na(kown)]$kown, ref_id = "2020", concurrent = 1L,
                               conc_type = "municipal first round (regional source)"),
              fill = TRUE)
conc <- conc[, .SD[1], by = .(ref_id, key_own)]

# Electoral cycle: did the municipality vote for mayor (first round) on each past
# date? v2017 = 1 means it voted in June 2017 and is therefore due again in June
# 2022. This is used later to check that our results come from the regular
# five-year calendar and not from councils dissolved early.
cycle_dates <- c(v2012 = "2012-05-06", v2015 = "2015-05-31", v2016 = "2016-06-05",
                 v2017 = "2017-06-11", v2018 = "2018-06-10", v2019 = "2019-05-26",
                 v2020 = "2020-09-20", v2020oct = "2020-10-25", v2021 = "2021-10-03",
                 v2022 = "2022-06-12", v2023 = "2023-05-14", v2024 = "2024-06-09",
                 v2025 = "2025-05-25")
cyc <- data.table(kk = tg_all$key); setnames(cyc, "kk", "key")
for (nm in names(cycle_dates)) {
  rows <- com[type == "municipal" & date == as.IDate(cycle_dates[nm]) & turno == 1L]
  mk <- unique(na.omit(rows$key22))
  vlog(sprintf("Cycle file %s: municipalities matched to the 2022 list", nm),
       sprintf("%d of %d", length(mk), uniqueN(rows$key)))
  cyc[, (nm) := as.integer(key %in% mk)]
}

# ---------------------------------------------------------------------
# 6. Covariates: background characteristics of each municipality
# ---------------------------------------------------------------------
# Used to describe the municipalities, to check that those with and without a
# local election look alike, and to study which groups react more.
#   6a. party vote shares, Chamber 2018 and European elections 2019 (by name)
#   6b. population and age structure, ISTAT, 1 January 2020 and 2022 (by code)
#   6c. taxable income per taxpayer, MEF, tax years 2019 and 2021 (by code)
#   6d. education, ISTAT census 2021 (by code)
#   plus area and altitude from section 3
cov_dir <- file.path(raw, "covariates")

# 6a. Chamber 2018 and European 2019: list shares (matched by name)
party <- function(l) fcase(
  grepl("MOVIMENTO 5 STELLE", l), "m5s", grepl("^LEGA", l), "lega",
  grepl("PARTITO DEMOCRATICO", l), "pd", grepl("FORZA ITALIA", l), "fi",
  grepl("FRATELLI D'ITALIA", l), "fdi", grepl("LIBERI E UGUALI", l), "leu",
  grepl("^\\+EUROPA", l), "piu_europa", default = "other")
# shares(): from votes per list to each party's share of the votes, per municipality.
shares <- function(x, prefix) {            # x: rc_key, party, v
  w <- dcast(x[, .(v = sum(v, na.rm = TRUE)), by = .(rc_key, party)], rc_key ~ party,
             value.var = "v", fill = 0)
  pc <- setdiff(names(w), "rc_key")
  w[, tot := rowSums(.SD), .SDcols = pc]
  for (p in pc) w[, (paste0(prefix, p)) := get(p) / tot]
  w[, c("rc_key", paste0(prefix, pc)), with = FALSE]
}
d <- rdz(file.path(cov_dir, "chamber", "camera-20180304", "Camera2018_livComune.zip"))
d[, reg := sub("\\s*[0-9]+$", "", CIRCOSCRIZIONE)]
lists <- unique(d[, .(reg, COMUNE, COLLEGIOUNINOMINALE, LISTA, v = num(VOTI_LISTA))])
lists[, `:=`(party = party(LISTA), rc_key = paste(rkey(reg), nkey(COMUNE), sep = "|"))]
p18 <- shares(lists, "sh18_")
p18[, sh18_right := sh18_lega + sh18_fi + sh18_fdi]
p18[, key := match_keys(rep(NA_character_, .N), rc_key, tg_all)]
vlog("Chamber 2018: municipalities matched to the 2022 list (region + name)",
     sprintf("%d of %d", sum(!is.na(p18$key)), nrow(p18)))
p18 <- p18[!is.na(key)][!duplicated(key)][, rc_key := NULL]

d <- rdz(file.path(raw, "european", "europee-20190526.zip"))
d[, `:=`(key0 = paste(rkey(REGIONE), pkey(PROVINCIA), nkey(COMUNE), sep = "|"),
         rc_key = paste(rkey(REGIONE), nkey(COMUNE), sep = "|"))]
d[, key := match_keys(key0, rc_key, tg_all)]
vlog("European 2019: municipalities matched to the 2022 list",
     sprintf("%d of %d", uniqueN(d[!is.na(key)]$key0), uniqueN(d$key0)))
d <- d[!is.na(key)]
t19 <- unique(d[, .(key, e = num(ELETTORI), v = num(VOTANTI))])[
  , .(turnout19 = sum(v) / sum(e)), by = key]
p19 <- shares(d[, .(rc_key = key, party = party(LISTA), v = num(VOTI_LISTA))], "sh19_")
setnames(p19, "rc_key", "key")
p19 <- merge(p19, t19, by = "key")

# 6b. ISTAT population by age, 1 January 2020 and 2022
read_pop <- function(year) {
  p <- read_zip(file.path(cov_dir, "municipalities", sprintf("POSAS_%d_it_Comuni.zip", year)),
                skip = 1, sep = ";", encoding = "UTF-8", colClasses = list(character = "Codice comune"))
  setnames(p, c("Codice comune", "Età", "Totale"), c("istat", "age", "tot"))
  p <- p[age != 999]
  out <- p[, .(pop = sum(tot), pop18 = sum(tot[age >= 18]),
               sh65 = sum(tot[age >= 65]) / sum(tot),
               sh1834 = sum(tot[age >= 18 & age <= 34]) / sum(tot[age >= 18])), by = istat]
  setnames(out, c("pop", "pop18", "sh65", "sh1834"), paste0(c("pop", "pop18", "sh65_", "sh1834_"), year))
  out
}
pop22 <- read_pop(2022); pop20 <- read_pop(2020)
vlog("ISTAT population 1 Jan 2022: municipalities / residents",
     sprintf("%d / %s", nrow(pop22), format(sum(pop22$pop2022), big.mark = ",")))

# 6c. MEF taxable income per taxpayer, tax years 2019 and 2021
read_inc <- function(year) {
  f <- file.path(cov_dir, "income",
                 sprintf("Redditi_e_principali_variabili_IRPEF_su_base_comunale_CSV_%d.csv", year))
  m <- suppressWarnings(fread(f, sep = ";", encoding = "Latin-1", colClasses = "character", fill = TRUE))
  out <- data.table(istat = m[["Codice Istat Comune"]],
                    inc = num(m[["Reddito imponibile - Ammontare in euro"]]) / num(m[["Numero contribuenti"]]))
  out <- out[grepl("^[0-9]{6}$", istat)][!duplicated(istat)]
  setnames(out, "inc", paste0("income", year)); out
}
inc21 <- read_inc(2021); inc19 <- read_inc(2019)

# 6d. ISTAT census 2021: highest qualification of residents aged 9 and over.
#     The export has free-text notes after column 14: read the data columns only.
e <- read_zip(file.path(cov_dir, "education", "ISTAT_DCSS_ISTR_LAV_PEN_2_TV_1_comuni_2021_2022.zip"),
              select = 1:14, fill = TRUE, colClasses = "character", encoding = "UTF-8")
e <- e[grepl("^[0-9]{6}$", REF_AREA) & TIME_PERIOD == "2021"]
e <- dcast(e, REF_AREA ~ EDU_ATTAIN, value.var = "Osservazione", fun.aggregate = function(z) num(z)[1], fill = 0)
for (v in c("BL", "ML_RDD", "NED", "PSE")) if (!v %in% names(e)) e[, (v) := 0]
edu <- e[, .(istat = REF_AREA, sh_tertiary = (BL + ML_RDD) / ALL, sh_primary_or_less = (NED + PSE) / ALL)]

# One row per municipality of the reference list with all code-based covariates.
covs <- Reduce(function(a, b) merge(a, b, by = "istat", all.x = TRUE),
               list(tg_all[!is.na(istat), .(key, istat)], pop22, pop20, inc21, inc19, edu, geo))
covs[, density := pop2022 / area_km2]
for (v in c("pop2022", "income2021", "sh_tertiary", "altitude"))
  vlog(sprintf("Covariate %s: municipalities of the 2022 list with a value", v),
       sprintf("%d of %d", sum(!is.na(covs[[v]])), nrow(tg_all)))

# ---------------------------------------------------------------------
# 7. Panel: put everything together
# ---------------------------------------------------------------------
# Start from the referendum results, give each row its stable id, then attach
# region and province, concurrency, electoral cycle and covariates. Finally
# compute the variables analysed later.
main_refs <- c("2016A", "2016D", "2020", "2022", "2025", "2026")
pan <- copy(ref)
vlog("Panel rows (all regions, all referendums and questions)", nrow(pan))
vlog("Panel rows without a 2022 counterpart (mergers, renamings)", sum(is.na(pan$key22)),
     paste(head(unique(pan[is.na(key22) & rk %in% ordinary]$comune), 12), collapse = "; "))
pan[is.na(key22), key22 := key]          # keep them with their own id (unbalanced)
pan[, key := key22][, key22 := NULL]
stopifnot("duplicate municipality x referendum x question" = !anyDuplicated(pan[, .(key, ref_id, q)]))

# region, province and macro-area as in the 2022 list (stable across referendums)
pan <- merge(pan, tg_all[, .(key, rk22 = rk, pk22 = pk, istat)], by = "key", all.x = TRUE)
pan[is.na(rk22), `:=`(rk22 = rk, pk22 = pk)]
pan[, `:=`(ordinary = as.integer(rk22 %in% ordinary), macro = macro_of[rk22],
           prov = paste(rk22, pk22, sep = "|"), regional20 = as.integer(rk22 %in% regional_2020))]

pan <- merge(pan, conc, by = c("ref_id", "key_own"), all.x = TRUE)
pan[is.na(concurrent), concurrent := 0L]
pan <- merge(pan, cyc, by = "key", all.x = TRUE)
pan <- merge(pan, p18, by = "key", all.x = TRUE)
pan <- merge(pan, p19, by = "key", all.x = TRUE)
pan <- merge(pan, covs[, !"istat"], by = "key", all.x = TRUE)

# balanced: the municipality appears in all six referendums 2016-2026, so it can be
# compared with itself over time. stable_size: its electorate never changed by more
# than 25%, which rules out mergers.
pres <- pan[q == 1 & ref_id %in% main_refs, .(n_refs = uniqueN(ref_id),
                      e16 = electors[ref_id == "2016A"][1],
                      emax = max(electors), emin = min(electors)), by = key]
pres[, balanced := as.integer(n_refs == length(main_refs))]
pres[, stable_size := as.integer(balanced == 1 & emax / emin < 1.25)]
pan <- merge(pan, pres[, .(key, n_refs, balanced, stable_size, e16)], by = "key", all.x = TRUE)
pan[is.na(balanced), `:=`(balanced = 0L, stable_size = 0L)]

# Outcomes. "per elector" (_pe) means divided by the number of electors: turnout,
# YES and NO then add up, which is what lets us split the extra voters into YES,
# NO and blank. yes_share is the usual YES share of valid votes.
pan[, `:=`(turnout = voters / electors, yes_pe = yes / electors, no_pe = no / electors,
           valid_pe = (yes + no) / electors, blankinv_pe = (blank + invalid) / electors,
           yes_share = yes / (yes + no))]
pan[, refq := paste(ref_id, q, sep = "_")]
# Ballot refusal: local-election voters minus referendum voters held the same day
# (a net shortfall: those who voted only for mayor minus those who voted only in the
# referendum; see 04_main.R). rolloff is its share of local-election voters. Only
# defined where a local election was concurrent.
pan[, `:=`(declined = local_voters - voters, rolloff = (local_voters - voters) / local_voters)]

# conc09, conc20, conc22, conc25: 1 if the municipality had a local election on that
# referendum's day. Unlike `concurrent`, these are the same on every row of the
# municipality, so groups can be compared in any year (for example the 2022 group in 2016).
qmin <- pan[, .(q = min(q)), by = ref_id]
for (r in c("2009", "2020", "2022", "2025")) {
  g <- pan[ref_id == r & q == qmin[ref_id == r]$q, .(key, cc = concurrent)]
  setnames(g, "cc", paste0("conc", substr(r, 3, 4)))
  pan <- merge(pan, g, by = "key", all.x = TRUE)
}
for (v in c("conc09", "conc20", "conc22", "conc25")) pan[is.na(get(v)), (v) := 0L]

setcolorder(pan, c("key", "istat", "ref_id", "date", "q", "refq"))
setorder(pan, key, date, q)
fwrite(pan[, !c("rk", "pk", "ck", "rc_key", "invalid_rep", "key_own", "istat_own")], file.path(proc, "panel.csv.gz"))

o <- pan[ordinary == 1]
vlog("Municipalities in panel (ordinary-statute)", uniqueN(o$key))
vlog("Municipalities present in all six referendums 2016-2026 (ordinary-statute)",
     uniqueN(o[balanced == 1]$key))
vlog("... of which electorate stable (max/min < 1.25)", uniqueN(o[stable_size == 1]$key))
vlog("2022 concurrent municipalities (ordinary-statute / all regions in the files)",
     sprintf("%d / %d", uniqueN(o[conc22 == 1]$key), uniqueN(pan[conc22 == 1]$key)))
vlog("2020 concurrent municipalities (ordinary-statute / all regions)",
     sprintf("%d / %d", uniqueN(o[conc20 == 1]$key), uniqueN(pan[conc20 == 1]$key)))
vlog("2025 concurrent municipalities (ordinary-statute / all regions)",
     sprintf("%d / %d", uniqueN(o[conc25 == 1]$key), uniqueN(pan[conc25 == 1]$key)))
vlog("2009 concurrent municipalities (ordinary-statute): municipal runoff / provincial runoff / either",
     sprintf("%d / %d / %d",
             uniqueN(o[ref_id == "2009" & !is.na(local_voters_mun)]$key),
             uniqueN(o[ref_id == "2009" & !is.na(local_voters_prov)]$key),
             uniqueN(o[conc09 == 1]$key)))
vlog("2022 concurrent and voted in June 2017 (on cycle)", uniqueN(o[conc22 == 1 & v2017 == 1]$key))
vlog("2022 concurrent but did not vote in June 2017 (off cycle)", uniqueN(o[conc22 == 1 & v2017 == 0]$key))
vlog("2020 concurrent and voted in May 2015 (on cycle)", uniqueN(o[conc20 == 1 & v2015 == 1]$key))
vlog("Duplicate key x referendum x question rows in panel", sum(duplicated(pan[, .(key, ref_id, q)])))
# ballot refusal by episode (first question; ordinary-statute; all local voters)
for (r in c("2009", "2020", "2022", "2025")) {
  x <- o[ref_id == r & q == qmin[ref_id == r]$q & concurrent == 1 & !is.na(local_voters)]
  vlog(sprintf("Ballot refusal %s: municipalities / local voters / referendum voters / declined %%", r),
       sprintf("%d / %s / %s / %.1f", nrow(x), format(sum(x$local_voters), big.mark = ","),
               format(sum(x$voters), big.mark = ","),
               100 * (sum(x$local_voters) - sum(x$voters)) / sum(x$local_voters)))
}

# ---------------------------------------------------------------------
# 8. Codebook and log of checks
# ---------------------------------------------------------------------
# The codebook lists every panel variable with its meaning; keep it in step with
# the code above. The log of checks is printed and saved.
cb <- c(
  key = "Municipality id: region|province|name as in the June 2022 referendum file (own id if no 2022 counterpart)",
  istat = "ISTAT municipality code (6 digits, text), list of 31 Dec 2021",
  ref_id = "Referendum: 2009, 2011, 2016A (April), 2016D (December), 2020, 2022, 2025, 2026",
  date = "Referendum date (first day)", q = "Question number within the referendum",
  refq = "ref_id and question", quorum = "TRUE if a turnout quorum applied (abrogative referendums)",
  kind = "abrogative or constitutional", question = "Question text or short label",
  regione = "Region as written in the source file", provincia = "Province as written in the source file",
  comune = "Municipality as written in the source file",
  electors = "Electors (referendum, in Italy)", voters = "Voters (referendum)",
  yes = "YES votes", no = "NO votes", blank = "Blank ballots",
  invalid = "Invalid and contested ballots (voters - yes - no - blank where not reported)",
  rk22 = "Region key in the 2022 list", pk22 = "Province key in the 2022 list",
  ordinary = "1 if ordinary-statute region (main sample)", macro = "North, Centre or South",
  prov = "Province id (region|province, 2022 list): fixed-effect variable",
  regional20 = "1 if the region also held regional elections on 20-21 Sep 2020",
  concurrent = "1 if a local election was held in the municipality on this referendum's day",
  conc_type = "Type of concurrent local election (first round, runoff, provincial runoff)",
  local_voters_mun = "Voters in the concurrent municipal election",
  local_voters_prov = "Voters in the concurrent provincial runoff (2009)",
  local_electors = "Electors of the concurrent local election (larger of the two)",
  local_voters = "Voters in the concurrent local election (larger of municipal and provincial)",
  n_cand = "Mayoral candidates in the concurrent municipal election",
  margin = "Winner's margin over the runner-up, share of candidate votes",
  v2012 = "1 if the municipality voted for mayor (first round) on 6 May 2012; v2015 ... v2025 likewise",
  sh18_ = "sh18_*: list shares, Chamber of Deputies 2018 (sh18_right = Lega + FI + FdI)",
  sh19_ = "sh19_*: list shares, European elections 2019", turnout19 = "Turnout, European elections 2019",
  pop2022 = "Residents, 1 Jan 2022 (pop2020: 1 Jan 2020)", pop182022 = "Residents aged 18+, 1 Jan 2022",
  sh65_2022 = "Share of residents aged 65+, 1 Jan 2022", sh1834_2022 = "Share of adults aged 18-34, 1 Jan 2022",
  income2021 = "Taxable income per taxpayer, tax year 2021, euro (income2019 likewise)",
  sh_tertiary = "Share of residents aged 9+ with tertiary education, census 2021",
  sh_primary_or_less = "Share of residents aged 9+ with primary education or none, census 2021",
  area_km2 = "Area, km2", altitude = "Altitude of the municipal centre, metres",
  density = "Residents per km2 (2022)",
  n_refs = "Number of the six referendums 2016-2026 in which the municipality appears",
  balanced = "1 if present in all six referendums 2016-2026",
  stable_size = "1 if balanced and electorate max/min < 1.25", e16 = "Electors in April 2016",
  turnout = "voters / electors", yes_pe = "yes / electors", no_pe = "no / electors",
  valid_pe = "(yes + no) / electors", blankinv_pe = "(blank + invalid) / electors",
  yes_share = "yes / (yes + no)",
  declined = "local_voters - voters: local-election voters who did not vote in the referendum",
  rolloff = "declined / local_voters",
  conc09 = "1 if a municipal or provincial runoff was held on 21-22 June 2009",
  conc20 = "1 if the municipality voted for mayor on 20-21 Sep 2020",
  conc22 = "1 if the municipality voted for mayor on 12 June 2022",
  conc25 = "1 if a municipal runoff (or Sardinian first round) was held on 8-9 June 2025")
fwrite(data.table(variable = names(cb), description = unname(cb)), file.path(proc, "panel_codebook.csv"))
fwrite(rbindlist(verif), file.path(tabs, "data_verification.csv"))
print(rbindlist(verif)[, .(item, value)], nrows = 300)

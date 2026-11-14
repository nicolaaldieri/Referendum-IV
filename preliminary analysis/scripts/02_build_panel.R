# =====================================================================
#  02_build_panel.R -- municipality x referendum x question panel
#
#  Run from scripts/:   Rscript 02_build_panel.R
#  Input : data/raw/eligendo/extracted/...
#  Output: data/processed/referendum_long.csv.gz   (all municipalities, all questions)
#          data/processed/municipal_elections.csv.gz (one row per municipality x election)
#          data/processed/panel.csv.gz              (analysis panel, ordinary-statute regions)
#          data/processed/partisanship_2018.csv.gz  (Chamber 2018 list shares)
#          output/tables/data_verification.csv       (rows, matching rates, checks)
# =====================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
  library(stringi)
})

root <- normalizePath("..")
ext  <- file.path(root, "data", "raw", "eligendo", "extracted")
proc <- file.path(root, "data", "processed")
tabs <- file.path(root, "output", "tables")
dir.create(proc, recursive = TRUE, showWarnings = FALSE)
dir.create(tabs, recursive = TRUE, showWarnings = FALSE)

verif <- list()                       # data-verification log
vlog  <- function(item, value, note = "") {
  verif[[length(verif) + 1]] <<- data.table(item = item, value = as.character(value), note = note)
}

# ---------------------------------------------------------------------
# Name normalisation (no ISTAT codes in the files)
# ---------------------------------------------------------------------
nkey <- function(x) {
  x <- stri_trans_general(as.character(x), "Latin-ASCII")
  x <- toupper(x)
  gsub("[^A-Z]", "", x)
}
# provinces whose names are spelled differently across files
prov_alias <- c(
  "REGGIONELLEMILIA" = "REGGIOEMILIA", "REGGIODICALABRIA" = "REGGIOCALABRIA",
  "MONZAEBRIANZA" = "MONZAEDELLABRIANZA", "MONZA" = "MONZAEDELLABRIANZA",
  "PESAROURBINO" = "PESAROEURBINO", "FORLI" = "FORLICESENA",
  "BARLETTAANDRIATRANI" = "BARLETTAANDRIATRANI", "MASSACARRARA" = "MASSACARRARA",
  "BOLZANOBOZEN" = "BOLZANO", "VALLEDAOSTAVALLEEDAOSTE" = "VALLEDAOSTA",
  "AOSTA" = "AOSTA"
)
pkey <- function(x) { k <- nkey(x); ifelse(k %in% names(prov_alias), prov_alias[k], k) }
reg_alias <- c("VALLEDAOSTAVALLEEDAOSTE" = "VALLEDAOSTA", "TRENTINOALTOADIGESUDTIROL" = "TRENTINOALTOADIGE")
rkey <- function(x) { k <- nkey(x); ifelse(k %in% names(reg_alias), reg_alias[k], k) }

ordinary <- c("PIEMONTE", "LOMBARDIA", "VENETO", "LIGURIA", "EMILIAROMAGNA", "TOSCANA",
              "UMBRIA", "MARCHE", "LAZIO", "ABRUZZO", "MOLISE", "CAMPANIA", "PUGLIA",
              "BASILICATA", "CALABRIA")
macro_of <- c(PIEMONTE = "North", LOMBARDIA = "North", VENETO = "North", LIGURIA = "North",
              EMILIAROMAGNA = "North", TOSCANA = "Centre", UMBRIA = "Centre", MARCHE = "Centre",
              LAZIO = "Centre", ABRUZZO = "South", MOLISE = "South", CAMPANIA = "South",
              PUGLIA = "South", BASILICATA = "South", CALABRIA = "South")

num <- function(x) suppressWarnings(as.numeric(gsub("[^0-9.-]", "", as.character(x))))

# ---------------------------------------------------------------------
# 1. Referendums
# ---------------------------------------------------------------------
read_txt_ref <- function(path, ref_id, date, quorum, kind) {
  d <- fread(path, sep = ";", encoding = "Latin-1", colClasses = "character", quote = "\"")
  data.table(ref_id = ref_id, date = as.IDate(date), quorum = quorum, kind = kind,
             q = as.integer(num(d$NUM_REFERENDUM)), question = d$QUESITO,
             regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
             electors = num(d$ELETTORI), voters = num(d$VOTANTI),
             yes = num(d$NUMVOTISI), no = num(d$NUMVOTINO), blank = num(d$SCHEDE_BIANCHE),
             invalid_rep = NA_real_)
}

refs <- list()
refs[["2009"]]  <- read_txt_ref(file.path(ext, "referendum-20090621/referendum-20090621.txt"),
                                "2009", "2009-06-21", TRUE, "abrogative")
refs[["2011"]]  <- read_txt_ref(file.path(ext, "referendum-20110612/referendum-20110612.txt"),
                                "2011", "2011-06-12", TRUE, "abrogative")
refs[["2016A"]] <- read_txt_ref(file.path(ext, "referendum-20160417/referendum-20160417.txt"),
                                "2016A", "2016-04-17", TRUE, "abrogative")
refs[["2016D"]] <- read_txt_ref(file.path(ext, "referendum-20161204/referendum-20161204.txt"),
                                "2016D", "2016-12-04", FALSE, "constitutional")
refs[["2020"]]  <- read_txt_ref(file.path(ext, "referendum-20200920/referendum-20200920.txt"),
                                "2020", "2020-09-20", FALSE, "constitutional")

# 2022: one csv per question
q22 <- rbindlist(lapply(1:5, function(k) {
  d <- fread(file.path(ext, sprintf("referendum-20220612/12062022_ReferendumItalia__Scrutini_quesito%d.csv", k)),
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
              "Separation of the careers of judges and prosecutors",
              "Lawyers' vote in judicial councils' evaluations",
              "Abolition of signature lists for CSM candidacies")
q22[, question := q22_text[q]]
refs[["2022"]] <- q22

# 2025: xlsx
d <- as.data.table(read_excel(file.path(ext, "referendum-20250608/OPENDATA_LivComune.xlsx")))
refs[["2025"]] <- data.table(ref_id = "2025", date = as.IDate("2025-06-08"), quorum = TRUE,
                             kind = "abrogative", q = as.integer(d$NUMQUESITO),
                             question = d$QUESITOREFERENDUM,
                             regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                             electors = num(d$ELETTORITOT), voters = num(d$VOTANTITOT),
                             yes = num(d$VOTIVALIDI_SI), no = num(d$VOTIVALIDI) - num(d$VOTIVALIDI_SI),
                             blank = num(d$SKBIANCHE),
                             invalid_rep = num(d$VOTANTITOT) - num(d$VOTIVALIDI) - num(d$SKBIANCHE))
# 2026: xlsx with three title rows
d <- as.data.table(read_excel(file.path(ext, "referendum-20260322/Referendum2026_OpenData_LivComune.xlsx"), skip = 3))
refs[["2026"]] <- data.table(ref_id = "2026", date = as.IDate("2026-03-22"), quorum = FALSE,
                             kind = "constitutional", q = 1L,
                             question = "Justice reform (ordinamento giurisdizionale)",
                             regione = d$REG, provincia = d$PROV, comune = d$COM,
                             electors = num(d$ELETTORITOTALI), voters = num(d$NUMVOTANTITOTALI),
                             yes = num(d$VOTISI), no = num(d$VOTIVALIDI) - num(d$VOTISI),
                             blank = num(d$SKBIANCHE),
                             invalid_rep = num(d$NUMVOTANTITOTALI) - num(d$VOTIVALIDI) - num(d$SKBIANCHE))

ref <- rbindlist(refs, use.names = TRUE)
ref <- ref[!is.na(comune) & comune != ""]
ref[, invalid := ifelse(is.na(invalid_rep), voters - yes - no - blank, invalid_rep)]
ref[, `:=`(rk = rkey(regione), pk = pkey(provincia), ck = nkey(comune))]
ref[, key := paste(rk, pk, ck, sep = "|")]
ref[, rc_key := paste(rk, ck, sep = "|")]

# duplicate keys within a referendum-question (should be none)
dups <- ref[, .N, by = .(ref_id, q, key)][N > 1]
vlog("Duplicate municipality keys within referendum-question", nrow(dups))
if (nrow(dups)) print(dups)

for (r in unique(ref$ref_id)) {
  x <- ref[ref_id == r]
  vlog(sprintf("Referendum %s: rows / municipalities / questions", r),
       sprintf("%d / %d / %d", nrow(x), uniqueN(x$key), uniqueN(x$q)))
  vlog(sprintf("Referendum %s: electors (all Italy, question 1)", r),
       format(sum(x[q == 1]$electors, na.rm = TRUE), big.mark = ","))
  vlog(sprintf("Referendum %s: turnout %% (Italy, q1)", r),
       round(100 * sum(x[q == 1]$voters, na.rm = TRUE) / sum(x[q == 1]$electors, na.rm = TRUE), 2))
  vlog(sprintf("Referendum %s: rows with voters != yes+no+blank+invalid", r),
       sum(abs(x$voters - x$yes - x$no - x$blank - x$invalid) > 0.5, na.rm = TRUE))
  vlog(sprintf("Referendum %s: rows with negative invalid or voters > electors", r),
       sum(x$invalid < 0 | x$voters > x$electors, na.rm = TRUE))
}
fwrite(ref[, .(ref_id, date, quorum, kind, q, question, regione, provincia, comune, key,
               electors, voters, yes, no, blank, invalid)],
       file.path(proc, "referendum_long.csv.gz"))

# ---------------------------------------------------------------------
# 2. Municipal elections (first rounds and runoffs)
# ---------------------------------------------------------------------
# Return one row per municipality x round with turnout and race competitiveness.
summarise_race <- function(dt) {
  # dt: comune-level identifiers + turno + electors/voters + candidate + candidate votes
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

read_txt_com <- function(path, date) {
  d <- fread(path, sep = ";", encoding = "Latin-1", colClasses = "character", quote = "\"")
  setnames(d, toupper(names(d)))
  dt <- data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                   turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORI),
                   m_voters = num(d$VOTANTI), cand = paste(d$COGNOME, d$NOME),
                   vcand = num(d$VOTI_CANDIDATO))
  out <- summarise_race(dt); out[, date := as.IDate(date)]; out
}

coms <- list()
for (f in c("20120506", "20150531", "20160605", "20170611", "20180610", "20190526",
            "20200920", "20201025")) {
  coms[[f]] <- read_txt_com(file.path(ext, sprintf("comunali-%s/comunali-%s.txt", f, f)),
                            sprintf("%s-%s-%s", substr(f, 1, 4), substr(f, 5, 6), substr(f, 7, 8)))
}
# 2021 (txt with lower-case names and different columns)
d <- fread(file.path(ext, "comunali-20211003/comunali-20211003.txt"), sep = ";",
           encoding = "Latin-1", colClasses = "character")
setnames(d, toupper(names(d)))
coms[["20211003"]] <- summarise_race(data.table(
  regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE, turno = as.integer(num(d$TURNO)),
  m_electors = num(d$ELETTORITOT), m_voters = num(d$VOTANTITOT),
  cand = paste(d$COGNOME, d$NOME), vcand = num(d$VOTICANDIDSINDACO)))[, date := as.IDate("2021-10-03")]
# 2022 first round (xlsx); runoffs on 26 June 2022 (not concurrent)
d <- as.data.table(read_excel(file.path(ext, "comunali-20220612/Scrutini_Primo_Turno.xlsx")))
coms[["20220612"]] <- summarise_race(data.table(
  regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE, turno = 1L,
  m_electors = num(d$ELETTORITOTALI), m_voters = num(d$VOTANTITOTALI),
  cand = paste(d$NUMCANDIDATO, d$COGNOME, d$NOME), vcand = num(d$VOTICAND)))[, date := as.IDate("2022-06-12")]
d <- as.data.table(read_excel(file.path(ext, "comunali-20220612/Scrutini_Secondo_Turno.xlsx")))
setnames(d, toupper(names(d)))
coms[["20220626"]] <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                        turno = 2L, m_electors = num(d$ELETTORITOTALI),
                                        m_voters = num(d$VOTANTITOTALI)))[, date := as.IDate("2022-06-26")]
# 2023 and 2024 (only membership is needed)
d <- as.data.table(read_excel(file.path(ext, "comunali-20230514/comunali-20230514.xlsx")))
setnames(d, toupper(names(d)))
coms[["20230514"]] <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                        turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORITOT),
                                        m_voters = num(d$VOTANTITOT)))[, date := as.IDate("2023-05-14")]
d <- fread(file.path(ext, "comunali-20240609/comunali-20240609__scrutini.csv"), sep = ";",
           encoding = "Latin-1", colClasses = "character")
coms[["20240609"]] <- unique(data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                        turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORI),
                                        m_voters = num(d$NUMVOTANTITOTALI)))[, date := as.IDate("2024-06-09")]
# 2025: first round 25 May (TURNO 1), runoffs 8 June = referendum day (TURNO 2);
# Sardinian first rounds on 8 June are in a separate file.
d <- as.data.table(read_excel(file.path(ext, "comunali-20250525/comunali-20250525__OPENDATA_Scrutini.xlsx")))
coms[["20250525"]] <- data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                 turno = as.integer(num(d$TURNO)), m_electors = num(d$ELETTORITOT),
                                 m_voters = num(d$VOTANTITOT))[, date := fifelse(turno == 2L, as.IDate("2025-06-08"), as.IDate("2025-05-25"))]
d <- as.data.table(read_excel(file.path(ext, "comunali-20250608/comunali-20250608__OPENDATA_Scrutini_LivComune.xlsx")))
coms[["20250608"]] <- data.table(regione = d$REGIONE, provincia = d$PROVINCIA, comune = d$COMUNE,
                                 turno = 1L, m_electors = num(d$ELETTORITOTALI),
                                 m_voters = num(d$VOTANTITOTALI))[, date := as.IDate("2025-06-08")]

com <- rbindlist(coms, use.names = TRUE, fill = TRUE)
com[, `:=`(rk = rkey(regione), pk = pkey(provincia), ck = nkey(comune))]
com[, key := paste(rk, pk, ck, sep = "|")]
com[, rc_key := paste(rk, ck, sep = "|")]
com[, m_turnout := m_voters / m_electors]
fwrite(com[, .(date, turno, regione, provincia, comune, key, m_electors, m_voters, m_turnout,
               n_cand, margin)], file.path(proc, "municipal_elections.csv.gz"))
for (dd in sort(unique(as.character(com$date)))) {
  x <- com[as.character(date) == dd]
  vlog(sprintf("Municipal elections %s: municipalities (rounds)", dd),
       sprintf("%d (%s)", uniqueN(x$key), paste(sort(unique(x$turno)), collapse = ",")),
       sprintf("ordinary-statute: %d", uniqueN(x[rk %in% ordinary]$key)))
}

# ---------------------------------------------------------------------
# 3. Match municipal-election keys to referendum keys
# ---------------------------------------------------------------------
# primary key: region|province|municipality ; fallback: region|municipality if unique
match_keys <- function(k, rck, target) {
  # target: data.table with key, rc_key (unique municipalities of the reference file)
  out <- ifelse(k %in% target$key, k, NA_character_)
  uniq_rc <- target[, .N, by = rc_key][N == 1]$rc_key
  miss <- is.na(out) & rck %in% uniq_rc
  out[miss] <- target$key[match(rck[miss], target$rc_key)]
  out
}

ref_target <- function(r) unique(ref[ref_id == r, .(key, rc_key)])

conc_def <- list(
  "2020"  = list(ref = "2020", rows = com[date == as.IDate("2020-09-20") & turno == 1]),
  "2022"  = list(ref = "2022", rows = com[date == as.IDate("2022-06-12") & turno == 1]),
  "2025"  = list(ref = "2025", rows = com[date == as.IDate("2025-06-08")])
)
conc <- rbindlist(lapply(names(conc_def), function(r) {
  cd <- conc_def[[r]]
  tg <- ref_target(cd$ref)
  mk <- match_keys(cd$rows$key, cd$rows$rc_key, tg)
  vlog(sprintf("Concurrency %s: municipal-election municipalities matched to referendum file", r),
       sprintf("%d of %d", sum(!is.na(mk)), length(mk)),
       sprintf("ordinary-statute matched: %d of %d",
               sum(!is.na(mk) & cd$rows$rk %in% ordinary), sum(cd$rows$rk %in% ordinary)))
  if (any(is.na(mk))) message("Unmatched (", r, "): ",
                              paste(head(cd$rows$key[is.na(mk)], 20), collapse = "; "))
  data.table(ref_id = cd$ref, kk = mk, concurrent = 1L,
             conc_type = ifelse(cd$rows$turno == 2L, "runoff", "first round"),
             m_turnout = cd$rows$m_turnout, n_cand = cd$rows$n_cand, margin = cd$rows$margin,
             m_electors = cd$rows$m_electors)[!is.na(kk)]
}))
setnames(conc, "kk", "key")
conc <- conc[, .SD[1], by = .(ref_id, key)]

# Cycle membership: municipality voted (first round) at a given past date
cycle_dates <- c(v2012 = "2012-05-06", v2015 = "2015-05-31", v2016 = "2016-06-05",
                 v2017 = "2017-06-11", v2018 = "2018-06-10", v2019 = "2019-05-26",
                 v2020 = "2020-09-20", v2020oct = "2020-10-25", v2021 = "2021-10-03",
                 v2022 = "2022-06-12", v2023 = "2023-05-14", v2024 = "2024-06-09",
                 v2025 = "2025-05-25")
tg_all <- unique(ref[ref_id == "2022", .(key, rc_key)])     # 2022 boundaries as reference
cyc <- data.table(kk = tg_all$key); setnames(cyc, "kk", "key")
for (nm in names(cycle_dates)) {
  rows <- com[date == as.IDate(cycle_dates[nm]) & turno == 1]
  mk <- unique(na.omit(match_keys(rows$key, rows$rc_key, tg_all)))
  vlog(sprintf("Cycle file %s: municipalities matched to 2022 referendum list", nm),
       sprintf("%d of %d", length(mk), uniqueN(rows$key)))
  cyc[, (nm) := as.integer(key %in% mk)]
}

# ---------------------------------------------------------------------
# 4. Chamber 2018: list shares by municipality (pre-treatment partisanship)
# ---------------------------------------------------------------------
d <- fread(file.path(ext, "camera-20180304/Camera2018_livComune.txt"), sep = ";",
           encoding = "Latin-1", colClasses = "character")
d[, reg := sub("\\s*[0-9]+$", "", CIRCOSCRIZIONE)]
d[, vl := num(VOTI_LISTA)]
lists <- unique(d[, .(reg, COMUNE, COLLEGIOUNINOMINALE, LISTA, vl)])
party <- function(l) fcase(
  grepl("MOVIMENTO 5 STELLE", l), "m5s", grepl("^LEGA", l), "lega",
  grepl("PARTITO DEMOCRATICO", l), "pd", grepl("FORZA ITALIA", l), "fi",
  grepl("FRATELLI D'ITALIA", l), "fdi", grepl("LIBERI E UGUALI", l), "leu",
  grepl("EUROPA", l), "piu_europa", default = "other")
lists[, party := party(LISTA)]
p18 <- lists[, .(v = sum(vl, na.rm = TRUE)), by = .(reg, COMUNE, party)]
p18 <- dcast(p18, reg + COMUNE ~ party, value.var = "v", fill = 0)
pcols <- setdiff(names(p18), c("reg", "COMUNE"))
p18[, tot := rowSums(.SD), .SDcols = pcols]
for (p in pcols) p18[, (paste0("sh18_", p)) := get(p) / tot]
p18[, sh18_right := sh18_lega + sh18_fi + sh18_fdi]
p18[, rc_key := paste(rkey(reg), nkey(COMUNE), sep = "|")]
p18 <- p18[!duplicated(rc_key) & !rc_key %in% p18[duplicated(rc_key)]$rc_key]
mk <- match_keys(rep(NA_character_, nrow(p18)), p18$rc_key, tg_all)
p18[, key := mk]
vlog("Chamber 2018: municipalities matched to 2022 referendum list (by region+name)",
     sprintf("%d of %d", sum(!is.na(mk)), nrow(p18)))
p18 <- p18[!is.na(key), c("key", grep("^sh18_", names(p18), value = TRUE)), with = FALSE]
fwrite(p18, file.path(proc, "partisanship_2018.csv.gz"))

# ---------------------------------------------------------------------
# 5. Analysis panel: ordinary-statute regions, referendums 2016-2026
# ---------------------------------------------------------------------
main_refs <- c("2016A", "2016D", "2020", "2022", "2025", "2026")
# 2011 (abrogative, no concurrent elections that day) is kept as an extra pre-period;
# 2009 is kept in referendum_long only (concurrent runoffs not coded)
pan <- ref[ref_id %in% c("2011", main_refs) & rk %in% ordinary]

# harmonise keys across referendums: map each referendum's key to the 2022 key
# (identical in almost all cases; fallback on region+name)
pan[, key22 := match_keys(key, rc_key, tg_all)]
vlog("Panel rows (ordinary-statute, 2011 and 2016-2026, all questions)", nrow(pan))
vlog("Panel rows without a 2022 counterpart (mergers/renamings)", sum(is.na(pan$key22)),
     paste(head(unique(pan[is.na(key22)]$comune), 15), collapse = "; "))
pan[is.na(key22), key22 := key]          # keep them with their own id (unbalanced)
pan[, key := key22][, key22 := NULL]

pan <- merge(pan, conc, by = c("ref_id", "key"), all.x = TRUE)
pan[is.na(concurrent), `:=`(concurrent = 0L)]
pan <- merge(pan, cyc, by = "key", all.x = TRUE)
pan <- merge(pan, p18, by = "key", all.x = TRUE)
pan[, macro := macro_of[rk]]

# municipality presence and electorate stability (mergers / incorporations)
pres <- pan[q == 1 & ref_id %in% main_refs, .(n_refs = uniqueN(ref_id),
                      e16 = electors[ref_id == "2016A"][1],
                      e26 = electors[ref_id == "2026"][1],
                      emax = max(electors), emin = min(electors)), by = key]
pres[, balanced := as.integer(n_refs == length(main_refs))]
pres[, stable_size := as.integer(balanced == 1 & emax / emin < 1.25)]
pan <- merge(pan, pres[, .(key, n_refs, balanced, stable_size, e16)], by = "key", all.x = TRUE)
vlog("Municipalities in panel (ordinary-statute)", uniqueN(pan$key))
vlog("Municipalities present in all six referendums 2016-2026", sum(pres$balanced))
vlog("... of which electorate stable (max/min < 1.25)", sum(pres$stable_size))

# outcomes (per elector) and shares
pan[, `:=`(turnout = voters / electors, yes_pe = yes / electors, no_pe = no / electors,
           valid_pe = (yes + no) / electors, blankinv_pe = (blank + invalid) / electors,
           yes_share = yes / (yes + no))]
pan[, refq := paste(ref_id, q, sep = "_")]

# 2022 treatment-group classification
g <- pan[ref_id == "2022" & q == 1, .(key, conc22 = concurrent)]
g2 <- pan[ref_id == "2020" & q == 1, .(key, conc20 = concurrent)]
g3 <- pan[ref_id == "2025" & q == 1, .(key, conc25 = concurrent)]
pan <- Reduce(function(a, b) merge(a, b, by = "key", all.x = TRUE), list(pan, g, g2, g3))
for (v in c("conc22", "conc20", "conc25")) pan[is.na(get(v)), (v) := 0L]

vlog("2022 concurrent municipalities in panel (ordinary)", uniqueN(pan[conc22 == 1]$key))
vlog("2020 concurrent municipalities in panel (ordinary)", uniqueN(pan[conc20 == 1]$key))
vlog("2025 concurrent municipalities in panel (ordinary; runoffs)", uniqueN(pan[conc25 == 1]$key))
vlog("2022 concurrent and voted in June 2017 (on cycle)", uniqueN(pan[conc22 == 1 & v2017 == 1]$key))
vlog("2022 concurrent but did not vote in June 2017 (off cycle)", uniqueN(pan[conc22 == 1 & v2017 == 0]$key))
vlog("Voted in June 2017 but not concurrent in 2022", uniqueN(pan[conc22 == 0 & v2017 == 1]$key))
vlog("2020 concurrent and voted in May 2015 (on cycle)", uniqueN(pan[conc20 == 1 & v2015 == 1]$key))
vlog("2020 concurrent but did not vote in May 2015 (off cycle)", uniqueN(pan[conc20 == 1 & v2015 == 0]$key))

fwrite(pan, file.path(proc, "panel.csv.gz"))
fwrite(rbindlist(verif), file.path(tabs, "data_verification.csv"))
print(rbindlist(verif), nrows = 200)

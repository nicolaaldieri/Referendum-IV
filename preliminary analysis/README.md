# The silent majority: recovering referendum abstainers' preferences (referendum_iv)

Proposal and preliminary analysis for the FSS Module I group project (Option 2,
quasi-experimental study). Concurrent mayoral elections are used as an instrument
for referendum turnout in Italy; the Wald ratio identifies the YES share among the
voters mobilised by the municipal election (compliers).

Drafted with AI assistance (Claude). All numbers in the report come from the
scripts below; references were checked online on 4 November 2026.

## Contents

| Path | What it is |
|---|---|
| `referendum_iv.tex`, `referendum_iv.pdf` | The proposal (report) |
| `scripts/01_download.R` | Downloads the Eligendo open-data ZIPs and the GeoNames gazetteer; extracts them |
| `scripts/helpers/extract_zip.py` | ZIP extractor with ASCII-sanitised member names (some member names have legacy accented characters that break `unzip`); run as `python3 -I` |
| `scripts/02_build_panel.R` | Builds the municipality x referendum x question panel, concurrency and cycle flags, 2018 partisanship; writes `output/tables/data_verification.csv` |
| `scripts/03_preliminary_analysis.R` | Balance, event study, IV (first stage, reduced forms, Wald/2SLS), robustness, heterogeneity, counterfactuals |
| `scripts/04_weather.R` | Municipal coordinates (GeoNames), ERA5 rainfall from the Open-Meteo archive API, map, rain first stage |
| `scripts/05_bayesian.R` | Bayesian prototype: hierarchical Wald model with partial pooling by province (hand-written Gibbs sampler, validated in Stan); unweighted and elector-weighted province estimates; posterior full-turnout counterfactual |
| `data/raw/` | Files as downloaded (`eligendo/`, `geonames/`, `weather/` JSON responses) plus extracted copies |
| `data/processed/` | Analysis datasets (`panel.csv.gz`, `referendum_long.csv.gz`, `municipal_elections.csv.gz`, `partisanship_2018.csv.gz`, `municipal_coordinates.csv.gz`, `rain_by_municipality.csv.gz`) |
| `output/figures/` | Figures used in the report (PDF) |
| `output/tables/` | Result tables (CSV) and LaTeX fragments (`tab_*.tex`) read by the report |

## How to reproduce

Requirements: R (>= 4.3) with `data.table`, `fixest`, `readxl`, `ggplot2`,
`patchwork`, `stringi`, `jsonlite`, `curl`, `cmdstanr` (optional, for the Stan
validation; CmdStan 2.38 was used); Python 3 (standard library only); a LaTeX
distribution with `latexmk`.

```sh
cd scripts
Rscript 01_download.R            # ~1 min; ~130 MB in data/raw
Rscript 02_build_panel.R         # ~10 s
Rscript 03_preliminary_analysis.R  # ~10 min (bootstrap)
Rscript 04_weather.R             # ~8 min on first run (API requests are spaced)
Rscript 05_bayesian.R            # ~15 min (Gibbs sampler in plain R + Stan check)
cd .. && latexmk -pdf referendum_iv.tex && latexmk -c
```

Scripts must be run from `scripts/` (paths are relative to it). Downloads are
skipped when the files already exist. Random seeds are fixed (`20261104`).

## Data provenance and licences

* **Ministry of the Interior, Eligendo open data** (Dipartimento per gli Affari
  Interni e Territoriali): referendum results by municipality (2009, 2011, April
  and December 2016, 2020, 2022, 2025, 2026), municipal elections (2012-2025),
  Chamber of Deputies 2018. List of files:
  <https://elezionistorico.interno.gov.it/eligendo/opendata.php>; files under
  `https://elezionistorico.interno.gov.it/daithome/documenti/opendata/<type>/<file>.zip`
  (redirects to `https://dait.interno.gov.it/documenti/opendata/`). Published as
  open data by the Ministry; cite the source. No personal data beyond the names
  of candidates (public), which we do not use.
* **GeoNames** gazetteer dump for Italy (`IT.zip`, feature code ADM3 = comune),
  licence CC BY 4.0, <https://download.geonames.org/export/dump/>. Used only for
  municipal coordinates.
* **Open-Meteo historical weather API** (ERA5 reanalysis, Copernicus Climate
  Change Service), <https://archive-api.open-meteo.com/v1/archive>; Open-Meteo data
  are CC BY 4.0 (attribution: Open-Meteo.com; ERA5: Hersbach et al., Copernicus
  C3S). Requests were batched (100 grid cells per call) and spaced by 12 seconds,
  well below the free-tier limits.

The data contain no individual-level information. Files were downloaded on
4 November 2026 (`data/raw/download_log.csv`).

## Known data issues (see report, Section 5)

* No ISTAT codes in the electoral files: municipalities are matched on a
  normalised region + province + name key (fallback: region + name when unique).
* Municipal elections in Sicily, Friuli-Venezia Giulia, Trentino-Alto Adige and
  Valle d'Aosta are not in the national files; Sardinian elections are partly in
  them (e.g. 65 Sardinian municipalities on 12 June 2022) but completeness could
  not be verified. The analysis is restricted to the 15 ordinary-statute regions.
* Municipal mergers: municipalities that do not exist in all six referendums
  2016-2026 are dropped from the balanced panel (6,481 of 6,813 keys kept).

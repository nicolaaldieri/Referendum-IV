# The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums

*An instrumental-variable analysis with Bayesian hierarchical pooling.*

Group project for **20886 Foundations of Social Sciences – Module I** (Empirical
Research Methods and Data Analysis), MSc in Economic and Social Sciences, Bocconi
University, A.Y. 2026–2027. **Group 13, Class 21.** Option 2: a quasi-experimental
study on existing data.

> **Status (last updated 15 Nov 2026):** abstract done; preliminary analysis done
> (see [`preliminary analysis/`](preliminary%20analysis/)); **raw data collection
> complete** (see [Data](#data)). Next: build the municipality panel in `scripts/`,
> then the TA meeting with first results.
> *Update this line every time the project moves forward.*

---

## Contents

1. [The idea in one paragraph](#the-idea-in-one-paragraph)
2. [Team](#team)
3. [Research question and hypotheses](#research-question-and-hypotheses)
4. [Research design](#research-design)
5. [Preliminary results](#preliminary-results)
6. [Data](#data)
7. [Repository structure](#repository-structure)
8. [How to reproduce](#how-to-reproduce)
9. [How we work together](#how-we-work-together)
10. [Roadmap and deadlines](#roadmap-and-deadlines)
11. [Related literature and contribution](#related-literature-and-contribution)
12. [Known issues and open decisions](#known-issues-and-open-decisions)
13. [Use of generative AI](#use-of-generative-ai)
14. [Changelog](#changelog)

---

## The idea in one paragraph

An Italian abrogative referendum is valid only if more than half of eligible voters
turn out. Opponents can therefore defeat a proposal by **abstaining** rather than
voting NO. Both the June 2022 (turnout 21%) and June 2025 (30%) referendums failed
the quorum, so we never see how the people who stayed home would have voted.
Because municipal councils follow five-year cycles, some municipalities happen to
elect their mayor **on the same day** as a national referendum. A concurrent local
election brings many extra people to the polling station. We use this as an
**instrument for referendum turnout**. The extra YES votes per extra voter reveal
how the voters mobilised by the local election (the *compliers*) vote, and we
compare them with people who vote anyway (the *always-voters*). If the quorum
makes abstention a strategy for NO supporters, compliers should be **less**
favourable to YES than always-voters in quorum referendums (2022, 2025). They
should **not** differ in the 2020 constitutional referendum, which had no quorum.

## Team

| Member | Main responsibilities |
|---|---|
| Nicola Aldieri | *to be assigned* |
| Tommaso Maria Bertolusso | *to be assigned* |
| Pietro De Giosa | *to be assigned* |
| Francesco Litterio | *to be assigned* |
| Georgina Margaret Smiles | *to be assigned* |

Every member must be able to present any part of the project and answer questions
on it (course rule), so responsibilities set who *leads* a part, not who *knows* it.

## Research question and hypotheses

**Research question.** How would abstainers in Italian quorum referendums vote if
they were brought to the polls? Does the turnout quorum make them differ from
regular voters?

| | Hypothesis | Test |
|---|---|---|
| **H1** (relevance) | A concurrent mayoral election raises referendum turnout | First stage |
| **H2** (strategic abstention) | Under a quorum, compliers are less pro-YES than always-voters; without a quorum (2020) the gap is about zero | Complier vs always-voter YES share; 2022 vs 2020 contrast |
| **H3** (counterfactual) | Higher turnout would change how close the quorum referendums came to passing | Universal-concurrency and full-turnout counterfactuals; Bayesian posterior probability of passing |
| **H4** (exclusion diagnostics) | Concurrency affects referendum outcomes only through turnout | Pretests, removed treatment, uncontested races, predicted-cycle instrument |

## Research design

- **Unit.** Municipality × referendum × question. Ordinary-statute regions only;
  special-statute regions run their own municipal calendars. The balanced panel
  has 6,481 municipalities.
- **Instrument.** `C = 1` if the municipality held a mayoral election on the
  referendum day: 753 municipalities in June 2022 (818 including Sardinia) and
  606 in September 2020.
- **Estimands.**
  - Complier YES share: the Wald ratio of the YES-vote reduced form over the
    turnout first stage, `θ_C = ρ_Y / (ρ_Y + ρ_N)`.
  - Always-voter YES share: `θ_A`.
  - Strategic gap: `Δ = θ_C − θ_A`.
  - The same decomposition is applied to NO and blank/invalid ballots.
- **Estimation.** First-difference regressions with province fixed effects. The
  baseline is April 2016 for 2022 and 2025, and December 2016 for 2020. Standard
  errors are clustered; Wald ratios are bootstrapped.
- **Identification checks.**
  - Balance tests.
  - Four pretests: Jun 2011, Apr 2016, Dec 2016, Sep 2020.
  - Removed-treatment periods (2025, 2026).
  - A predicted-cycle instrument: municipalities that voted in June 2017, which
    isolates the five-year cycle from early dissolutions.
  - Uncontested (single-candidate) races, where the local campaign gives little
    persuasion.
  - The quorum vs no-quorum contrast (2022 vs 2020).
- **Bayesian component.** A hierarchical Wald model with partial pooling by
  province. It uses a hand-written Gibbs sampler, validated against Stan via
  `cmdstanr`, and gives a posterior probability that each question would have
  passed at higher turnout.
- **Counterfactuals.**
  - Turnout under universal concurrency.
  - The full-turnout breakdown value `s*`: how pro-NO the remaining abstainers
    would have to be for the result to flip.
- **Validity.** The report discusses all four types: statistical conclusion,
  internal, construct and external.

## Preliminary results

These come from [`preliminary analysis/`](preliminary%20analysis/). They are
**not** final estimates: the final pipeline must reproduce or revise them.

| | 2022 (quorum) | 2020 (no quorum) |
|---|---|---|
| First stage (turnout, pp) | +38.9 | +24.0 |
| Complier YES share | 60.8% | – |
| Always-voter YES share | 71.4% | – |
| Gap Δ (pp, s.e.) | −10.6 (0.9) | +0.1 (1.3) |
| Difference 2022 − 2020 (pp, s.e.) | −10.7 (1.6) | |

Other preliminary findings:

- Balance and pre-trends are within ±0.5 pp.
- About a quarter of compliers cast blank or invalid ballots.
- Turnout under universal concurrency would have been about 46% in 2022, still
  below the quorum.
- The full-turnout verdict on 2022 questions 1–2 is close to a coin flip.
- A rainfall instrument was tested and dropped: its first stage is too weak.

## Data

All sources are public. Downloaded files are kept unmodified in `data/raw/`.

| Source | What we use | Where | Licence / terms |
|---|---|---|---|
| Ministry of the Interior, **Eligendo** open data | Referendum results by municipality: 21 Jun 2009, 12 Jun 2011, 17 Apr 2016, 4 Dec 2016, 20 Sep 2020, 12 Jun 2022, 8 Jun 2025, 22 Mar 2026 | <https://elezionistorico.interno.gov.it/eligendo/opendata.php> | Ministry open data; cite the source |
| Eligendo | Municipal (mayoral) elections 2012–2025: concurrency, candidates, contested or uncontested races | same page, type *comunali* | same |
| Eligendo | Chamber of Deputies 2018 (partisanship covariate) | same page, `camera-20180304` | same |
| ISTAT | Municipality codes and boundary changes (mergers, renames) | <https://www.istat.it/classificazione/codici-dei-comuni-delle-province-e-delle-regioni/>, <https://situas.istat.it> | CC BY 4.0 |
| Eligendo | Provincial elections June 2009, European elections May 2019, regional elections Sep 2020 | same page, types *provinciali*, *europee*, *regionali* | same |
| Regional governments | Special-statute municipal elections of 20–21 Sep 2020: Trentino-Alto Adige (decree no. 33/2020, [bollettino.regione.taa.it](https://bollettino.regione.taa.it/pdf/I-II/2020/32/BO/BO322001189473.pdf)), Valle d'Aosta (yearbook 2021, [table 9.2](https://www.regione.vda.it/statistica/pubblicazioni/annuari/annuario2021/SITE/9/2.PDF)), Friuli-Venezia Giulia ([elezioni.regione.fvg.it](https://elezioni.regione.fvg.it/)) | linked | official public documents |
| ISTAT | Population by age (heterogeneity, weights) | <https://demo.istat.it> (POSAS, "Comuni" download) | CC BY 4.0 |
| ISTAT | Altitude and area by municipality; boundaries on 1 Jan 2020 | <https://www.istat.it/classificazione/principali-statistiche-geografiche-sui-comuni/>, <https://www.istat.it/notizia/confini-delle-unita-amministrative-a-fini-statistici-al-1-gennaio-2018-2/> | CC BY 4.0 |
| ISTAT, permanent census | Education level by municipality (residents aged 9+) | IstatData, <https://esploradati.istat.it/databrowser/>, table "Popolazione residente di 9 anni e più per grado di istruzione ed età – comuni" | CC BY 4.0 |
| MEF | Taxable income (IRPEF) by municipality | <https://www1.finanze.gov.it/finanze/analisi_stat/public/index.php?search_class%5B0%5D=cCOMUNE&opendata=yes> (CSV per tax year) | open data |
| GeoNames | Municipal coordinates (preliminary analysis only; replaced by ISTAT boundaries) | <https://download.geonames.org/export/dump/> (`IT.zip`) | CC BY 4.0 |

**Format notes.**

- **Files after 2025 come at two levels.** The 2025 and 2026 releases have
  municipality-level files (`LivComune`) and polling-station files (`LivSez`). Use
  **`LivComune`**: the 2026 `LivSez` file is missing 21 municipalities in the
  province of Palermo. The two levels match exactly wherever both have the
  municipality.
- **No ISTAT codes.** Eligendo files identify municipalities by name and Ministry
  code only, so matching to ISTAT codes is a build step.
- **`Estero` files** report votes cast abroad and are not used in the
  municipality panel.

**What is in `data/raw/`** (as of 15 Nov 2026):

| Folder | Contents |
|---|---|
| `referendum/` | Referendums of 21 Jun 2009, 12 Jun 2011 (`.zip`), 17 Apr 2016, 4 Dec 2016, 20 Sep 2020, 12 Jun 2022, 8 Jun 2025, 22 Mar 2026 |
| `municipal/` | Municipal elections: every round from 6 May 2012 to 8 Jun 2025 (15 dates), plus June 2009 (`comunali-20090607.txt`: both rounds, `TURNO` 1 and 2; the 99 runoffs coincided with the 2009 referendum) |
| `provincial/` | Provincial elections of June 2009 (`provinciali-20090607.zip`, official Eligendo ZIP). The runoffs in 22 provinces (1,608 municipalities) coincided with the 2009 referendum. |
| `regional/` | Regional elections of 20 Sep 2020 (`regionali-20200920.zip`, official Eligendo ZIP): Veneto, Liguria, Campania, Puglia and Tuscany. **Marche is missing from the Ministry's release**, and Valle d'Aosta (special statute) is not on Eligendo. |
| `european/` | European Parliament elections of 26 May 2019, results by municipality (`europee-20190526.zip`, zipped by us; the 335 MB candidate-preference file in the official ZIP is not kept) |
| `municipal/special_statute_20200920/` | Official sources for the special-statute municipalities that voted on 20–21 Sep 2020, which Eligendo does not cover: Trentino-Alto Adige decree no. 33/2020, Valle d'Aosta yearbook table 9.2 and convening decree, Friuli-Venezia Giulia election-portal JSON. `scripts/00_special_statute_2020.py` turns them into `data/processed/special_statute_comunali_20200920.csv`. |
| `covariates/geography/` | ISTAT altitude (min, max, mean, municipal centre) and area in km² by municipality, 31 Dec 2021 (`Altimetria_Comuni-al-31_12_2021.xlsx`) |
| `covariates/boundaries/` | ISTAT municipal, provincial and regional boundaries on 1 Jan 2020, generalised (`Limiti01012020_g.zip`, official ISTAT ZIP; 7,904 municipal polygons with ISTAT codes and area) |
| `covariates/chamber/` | Chamber of Deputies 2018 (`Camera2018_livComune.zip` is the municipality-level file) |
| `covariates/municipalities/` | ISTAT resident population by age, sex and marital status on 1 Jan 2020 and 1 Jan 2022 (`POSAS_20xx_it_Comuni.zip`, with ISTAT codes) |
| `covariates/income/` | MEF taxable income (IRPEF) by municipality, tax years 2019 and 2021 (one CSV each; ISTAT and cadastral codes included) |
| `covariates/education/` | ISTAT permanent census: residents aged 9+ by highest qualification, every municipality, 31 Dec 2021 and 2022 (IstatData table `DCSS_ISTR_LAV_PEN_2_TV_1`, exported as CSV and zipped by us) |
| `covariates/` | ISTAT changes to municipalities 1991–2025 (`Variazioni-amministrative-…xlsx`) |

**Education file: how to read it.** ISTAT's export puts notes containing commas
after the data columns. Read only the first 14 columns:
`read_zip(<file>, select = 1:14, fill = TRUE, colClasses = "character")`. The six
exclusive education levels are `NED`, `PSE`, `LSE`, `USE_IF`, `BL` and `ML_RDD`,
and they sum to `ALL`. `IL`/`LBNA` split `NED`; `ML`/`RDD` split `ML_RDD`. A
missing level in a small municipality means zero.

**Still to add (optional):** the current ISTAT list of municipality codes
(`Elenco comuni italiani`). The POSAS, boundary and MEF files already carry ISTAT
codes, so this is only a convenience.

**2020 concurrency outside Eligendo.** 346 special-statute municipalities voted
on 20–21 Sep 2020: 269 in Trentino-Alto Adige, 66 in Valle d'Aosta and 11 in
Friuli-Venezia Giulia. Bondone and Terragnolo were called to vote but didn't, for
lack of candidate lists. With Eligendo's 606 that makes 952 concurrent
municipalities. Armillei & Cavallotti report 962 without a breakdown; reconcile
this in the replication.

**How raw files are stored.**

- **Large text files are kept as `.zip`.** These are the two POSAS files, the
  Chamber 2018 municipality file, the 2011 referendum and the census education
  file. Small CSVs, such as the MEF income files at 2 MB each, stay as they are.
- **Some ZIPs are kept exactly as published:** the provincial 2009, regional 2020
  and boundaries files. A shapefile can be read straight from its ZIP with `sf`
  (`st_read("/vsizip/<zip>/<path inside>.shp")`). `sf` is not installed yet.
- **We zipped these files ourselves.** Each ZIP holds one unmodified download,
  checked byte for byte against the original.
- **Excel files are not zipped.** An `.xlsx` is already compressed.
- **Never unzip into the repository.** Read the files directly with
  [`scripts/helpers/read_zip.R`](scripts/helpers/read_zip.R), which extracts to
  R's temporary folder:

```r
source("helpers/read_zip.R")   # from scripts/
pop22 <- read_zip("../data/raw/covariates/municipalities/POSAS_2022_it_Comuni.zip",
                  skip = 1, colClasses = list(character = "Codice comune"))
```

- **Keep ISTAT codes as text** (`colClasses` above), so leading zeros such as
  `001001` survive.
- **New downloads should stay zipped.** In Safari, untick "Open 'safe' files
  after downloading" (Settings > General) so ZIPs are kept as published.

## Repository structure

```
final project/
├── README.md                 this file
├── .gitignore
├── data/
│   ├── raw/                  files as downloaded, never edited by hand
│   │   ├── referendum/       referendum results by municipality (2009–2026)
│   │   ├── municipal/        municipal (mayoral) elections; special-statute 2020 sources
│   │   ├── provincial/       provincial elections 2009
│   │   ├── regional/         regional elections 2020
│   │   ├── european/         European elections 2019
│   │   └── covariates/       population, income, education, geography, boundaries,
│   │                         Chamber 2018, ISTAT code changes
│   └── processed/            datasets built by scripts (do not edit by hand)
├── scripts/                  final analysis pipeline (numbered, run in order)
│   └── helpers/              shared functions (read_zip.R)
├── output/                   figures and tables produced by scripts/
├── paper/                    abstract (abstract.tex/.pdf); final report and slides go here
└── preliminary analysis/     frozen proposal-stage package (see its own README)
```

`preliminary analysis/` is a reference snapshot. Do not develop in it; port and
improve its code in `scripts/`.

**Planned scripts** (update as they are written):

| Script | Purpose | Status |
|---|---|---|
| `00_special_statute_2020.py` | Builds the list of special-statute municipalities that voted on 20–21 Sep 2020, from official sources (Python; needs `pdftotext`) | done |
| `01_download.R` | Download Eligendo, ISTAT and MEF files into `data/raw/` | to do |
| `02_build_panel.R` | Clean, harmonise municipality codes, build the panel | to do |
| `03_descriptives.R` | Descriptive tables, maps, balance | to do |
| `04_iv_main.R` | First stage, reduced forms, Wald/2SLS, quorum contrast | to do |
| `05_robustness.R` | Pretests, removed treatment, predicted cycle, uncontested races, A&C replication | to do |
| `06_bayesian.R` | Hierarchical Wald model and counterfactuals | to do |

## How to reproduce

**Requirements**

- R ≥ 4.3 with these packages: `data.table`, `fixest`, `readxl`, `ggplot2`,
  `patchwork`, `stringi`, `jsonlite`, `curl`. `cmdstanr` (with CmdStan) is
  optional and only used for the Stan check.
- Python 3, standard library only, plus `pdftotext` (poppler; `brew install poppler` on macOS), for `00_special_statute_2020.py`.
- A LaTeX distribution with `latexmk`.

**Preliminary analysis (works today)**

```sh
cd "preliminary analysis/scripts"
Rscript 01_download.R
Rscript 02_build_panel.R
Rscript 03_preliminary_analysis.R
Rscript 05_bayesian.R
```

`04_weather.R` is the dropped rainfall analysis and is optional.

**Final pipeline**

Once `scripts/` is filled, run the scripts in numeric order from `scripts/`.
Random seeds are fixed (`20261104`).

**Paper**

```sh
cd paper && latexmk -pdf abstract.tex && latexmk -c
```

No API keys are needed. If one is ever needed, put it in `.Renviron`, which is
git-ignored, and never in code.

## How we work together

- **Branches.** `main` always holds working code. Work on a short-lived branch,
  e.g. `nicola/build-panel`, and open a pull request; another member reviews it
  before merging.
- **Pull before you start**, commit small, and write commit messages that say
  what changed, e.g. `Add 2009 referendum to panel`.
- **Never edit raw data.** Every transformation lives in a script.
- **Generated files.** Outputs in `output/` and `data/processed/` must be
  reproducible from scripts. Commit them only when the paper needs them.
- **Paths.** Use paths relative to the script's folder; no absolute paths such
  as `/Users/...`.
- **Keep findings, expectations and new estimates distinct** in the paper and in
  commit messages. Do not choose specifications to get significance.
- **Keep this README current:** the status line, the planned-scripts table, the
  roadmap checkboxes and the changelog.

## Roadmap and deadlines

| Date | Milestone |
|---|---|
| 10 Nov 2026 | Abstract (≤ 15 lines / 300 words) — `paper/abstract.pdf` |
| mid-Nov | TA appointment (one per group) with first results |
| 29 Nov 2026 | Final report (PNAS style, ≤ 3,000 words), slides and code on Blackboard |
| 30 Nov – 3 Dec 2026 | Presentation (max 12 minutes; every member speaks) |

**To do**

- [x] Choose the project and write the abstract
- [x] Preliminary analysis and feasibility check
- [ ] Assign responsibilities in the [Team](#team) table
- [x] Download the raw data (referendums 2009–2026, municipal/provincial/regional/European elections, ISTAT, MEF; special-statute 2020 list)
- [ ] Build the final panel with ISTAT codes and a merger crosswalk
- [ ] Port the main IV analysis and the quorum contrast to `scripts/`
- [ ] Replicate Armillei & Cavallotti (2021) for 2020 and reconcile with our +0.1 pp gap
- [ ] Explore the 2009 referendum held with municipal runoffs, a possible second quorum episode
- [ ] Robustness: pretests, removed treatment, predicted cycle, uncontested races
- [ ] Bayesian model and counterfactuals
- [ ] Write the report (all four validity types, AI disclosure, verified references)
- [ ] Slides and rehearsal

## Related literature and contribution

**What is known.**

- **Concurrent elections raise turnout.** Cantoni, Gazzè & Schafer (2021, *EJPE*)
  and Armillei & Cavallotti (2021, BAFFI CAREFIN WP 164) show this for Italy.
- **Turnout shocks have been used to profile marginal voters.** Rienks, Allers &
  Jong-A-Pin (2025, *Public Choice*) study the 2018 Dutch referendum; see also
  Schmid (2016), Fowler (2015, *PSRM*), Bratti et al. (2020, *JUE*), Munley et al.
  (2023) and Kogan, Lavertu & Peskowitz (2018, *AJPS*).
- **Evidence on strategic abstention under quorums** is mostly theoretical, from
  the lab, or cross-national: Herrera & Mattozzi (2010); Aguiar-Conraria &
  Magalhães (2010); Aguiar-Conraria, Magalhães & Vanberg (2016); Hizen (2021).

**Closest paper.** Armillei & Cavallotti (2021) study only the 2020 referendum,
which had no quorum. They use cross-sectional OLS and a border RDD and report
reduced-form effects with no complier estimates. Their YES effects imply a complier
gap that differs from ours for 2020, so **we must replicate and reconcile their
estimates.**

**Our contribution.** The method is not new; what is new is:

- applying it to a **binding** turnout quorum;
- a quorum vs no-quorum contrast within the same institution and the same
  instrument;
- a panel with pretests and removed-treatment periods;
- a YES/NO/blank complier decomposition;
- quorum counterfactuals.

Every reference must be checked against the original before it goes into the
paper.

## Known issues and open decisions

- **Municipality identifiers.** Eligendo has no ISTAT codes, so we need
  name-based matching plus a merger crosswalk. The balanced panel keeps 6,481 of
  6,813 municipality keys.
- **Special-statute regions** (Sicily, Sardinia, Valle d'Aosta, Trentino-Alto
  Adige, Friuli-Venezia Giulia) are excluded from the main sample. Sardinia can be
  added as a robustness check.
- **The 2026 `LivSez` file is incomplete.** Use `LivComune` (see [Data](#data)).
- **Decided (15 Nov 2026):** raw public data are committed to the repository,
  with large text files stored as `.zip` (see [Data](#data)).
- **Open decisions for the group:**
  - Should `preliminary analysis/` keep its own raw-data copies (about 130 MB,
    partly overlapping `data/raw/`)?
  - Should the dropped weather files stay in the repository?

## Use of generative AI

Generative AI (Claude, by Anthropic) was used for:

- literature search;
- drafting the abstract and the preliminary report;
- writing and debugging the R code;
- data collection: locating sources, checking downloads against the official
  files, and writing `scripts/00_special_statute_2020.py`;
- this README.

All numbers come from our scripts, and the group checks references and factual
claims against the original sources. The final report will include a disclosure
statement as the guidelines require. *Add each new substantive use here.*

## Changelog

Add a line, newest first, whenever something substantive changes.

- **2026-11-15** — Raw data reorganised into `referendum/`, `municipal/`, `covariates/`; 2011 and Dec 2016 referendums, all municipal elections 2012–2025, Chamber 2018 and ISTAT population 2020/2022, MEF income 2019/2021, census education 2021/2022, 2009 referendum, municipal and provincial elections, 2020 regional elections, 2020 boundaries, 2019 European elections and ISTAT altitude added; list of special-statute municipalities voting in Sep 2020 built from official sources (`scripts/00_special_statute_2020.py`); large text files stored as ZIP; `scripts/helpers/read_zip.R` added.
- **2026-11-14** — README and `.gitignore` added; repository initialised.
- **2026-11-10** — Abstract finalised (`paper/abstract.tex`).
- **2026-11-08** — Group chose the referendum IV project; preliminary analysis completed.

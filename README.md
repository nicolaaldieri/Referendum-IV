# The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums

*An instrumental-variable analysis with Bayesian hierarchical pooling.*

Nicola Aldieri, Tommaso Maria Bertolusso, Pietro De Giosa, Francesco Litterio,
Georgina Margaret Smiles. Group project for **20886 Foundations of Social
Sciences – Module I**, MSc in Economic and Social Sciences, Bocconi University,
A.Y. 2026–2027 (Group 13, Class 21; Option 2, a quasi-experimental study on
existing data).

| Read | |
|---|---|
| **The report** (5 pages, PNAS format) | [`paper/report/main.pdf`](paper/report/main.pdf) |
| **SI Appendix** (all further tables and figures) | [`paper/report/supplement.pdf`](paper/report/supplement.pdf) |
| **Slides** of the 12-minute presentation, with an appendix for questions | [`presentation/final/slides.pdf`](presentation/final/slides.pdf) |
| How we got there, step by step, and why | [`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md) |

---

## Contents

1. [The question and the design](#the-question-and-the-design)
2. [Main results](#main-results)
3. [How the estimates work](#how-the-estimates-work)
4. [Repository guide](#repository-guide)
5. [How to reproduce](#how-to-reproduce)
6. [Data](#data)
7. [Team](#team)
8. [Use of generative AI](#use-of-generative-ai)
9. [How to cite](#how-to-cite)

## The question and the design

An Italian abrogative referendum repeals a law only if YES wins a majority of
valid votes **and** a majority of all electors take part. Opponents can
therefore defeat a proposal by **staying home** rather than voting NO, and low
turnout voided 14 of the 18 questions put to voters since 2009. We ask who the
abstainers are: the **indifferent**, or the **opposed**?

Municipal councils serve five-year terms, so a calendar set years in advance
makes some municipalities elect their mayor **on the same day** as a national
referendum. In June 2022 this happened in 744 municipalities of our main sample.
The mayoral election brings electors to the polling station, where taking the
referendum ballot costs almost nothing extra. Comparing the change since 2016 in
these municipalities with that in others of the same province, we use the
mayoral election as an **instrument** for referendum turnout. It separates three
groups:

| Group | What they do | What they tell us |
|---|---|---|
| **Regular voters** | Vote in the referendum anyway | The benchmark |
| **Compliers** | Vote in the referendum only because the mayoral election brought them out | How abstainers vote when voting costs little |
| **Decliners** | Vote for mayor but not in the referendum (a refused ballot does not count toward the quorum) | How many seem to abstain on purpose; measured as a net shortfall of referendum voters |

The September 2020 constitutional referendum, also held with mayoral elections
but **without a quorum**, is the benchmark.

## Main results

**1. The mayoral election brought electors out.** In the six other referendums,
concurrent municipalities voted like the others of their provinces; on 12 June
2022 their turnout was 51% against 15%. The mayoral election raised referendum
turnout by 35.9 percentage points (elector-weighted).

![Figure 1: concurrent and other municipalities in seven referendums](output/figures/fig1_comparison.png)

**2. Under a quorum, compliers were less favourable to YES than regular voters,
but not opposed on average.** Bootstrap standard errors in brackets; the
elector-weighted columns are the headline.

| | June 2022 (quorum), weighted | June 2022, unweighted | Sept 2020 (no quorum), weighted | Sept 2020, unweighted |
|---|---|---|---|---|
| Concurrent municipalities | 744 | 744 | 604 | 604 |
| Effect on turnout = share of compliers (points) | 35.9 (1.4) | 39.1 (0.5) | 19.1 (1.1) | 24.5 (0.5) |
| YES share of compliers' valid ballots | 56.4% (1.2) | 60.8% (0.5) | 77.6% (2.9) | 72.9% (1.1) |
| YES share of regular voters' valid ballots | 70.4% (0.8) | 71.5% (0.5) | 70.5% (0.7) | 72.7% (0.4) |
| **Gap (points)** | **−14.0 (1.8)** | −10.7 (0.9) | +7.0 (3.4) | +0.3 (1.4) |
| 95% interval of the gap | −17.8 to −10.9 | −12.6 to −9.0 | −1.5 to +11.8 | −2.4 to +3.0 |

The gap is negative on every 2022 question, and on Q1 and Q2 compliers' valid
ballots were just under half YES. OLS, a descriptive benchmark, gives 60.1%.
In 2020 there is no robust gap. The two years differ in more than the quorum,
so the contrast between them is suggestive, not a causal effect of the quorum.

![Figure 3: compliers against regular voters wherever we can compare them](output/figures/fig3_compliers_regular.png)

**3. Under a quorum, referendum voters fell about one in seven short of mayoral
voters; without one, almost none did.** The shortfall is a net difference
between two official totals (there is no record of who refused a ballot).

| Referendum | Local election the same day | Municipalities | Local voters | Shortfall |
|---|---|---|---|---|
| June 2009, quorum | Municipal or provincial runoff | 1,675 | 6.73 million | 16.3% |
| June 2022, quorum | Municipal first round | 753 | 3.74 million | 14.9% |
| June 2025, quorum | Municipal runoff | 13 | 0.24 million | 14.6% |
| September 2020, no quorum | Municipal first round | 606 | 3.10 million | 0.2% |

Reading the shortfall as refusals, of every 100 electors where a mayor was
elected in 2022, 15 were regular voters, 36 compliers and 9 decliners, while 40
stayed home.

![Figure 2: the shortfall and the four groups of electors](output/figures/fig2_ballot_refusal.png)

**4. Robustness, and its weak spot.** Across twelve other specifications the
elector-weighted gap ranges from −10.2 to −15.4 points (unweighted −9.1 to
−11.9), and it is negative in all seventeen groups of municipalities. The same
gap appears in the quorum referendums of 2009 and 2025. Removing the small
pre-existing differences of earlier referendums leaves it between −10.4 and
−20.5; those of March 2026, after the treatment, would shrink the weighted gap
to −1.7 (95% interval −10.5 to 9.3), while the unweighted gap stays at −6.3 or
below. We also replicate the closest study (Armillei & Cavallotti 2021) and
reconcile it with our estimates (SI Appendix, section S8).

**5. What it implies (a model-based scenario).** Where a mayor was elected, YES
won all five questions but would have lost Q1 and Q2 had every decliner voted
NO. With a mayoral election in every municipality, a Bayesian multilevel model
puts posterior median national turnout at 49.3% (Q1; 95% credible interval 48.5
to 50.0), just short of the quorum; had the decliners taken the ballot, 57.7%.
In this scenario, reading the shortfall as refused ballots, refusing weighs more
than voting NO: the no-show paradox of turnout quorums.

![Figure 4: the model-based scenario](output/figures/fig4_outcome.png)

**Our contribution.** Using concurrent elections to profile marginal voters is
not new. To our knowledge, measuring how far referendum voters fall short of
voters in a concurrent election, and comparing abstainers' preferences with and
without a quorum using the same instrument, is.

## How the estimates work

- **Unit and sample.** Municipality × referendum × question. The main sample is
  the 6,496 municipalities of the fifteen ordinary-statute regions present in
  all six referendums from 2016 to 2026.
- **Comparison.** For each outcome, the change since a baseline referendum with
  no local elections anywhere (April 2016 for 2022, December 2016 for 2020),
  compared within province (province fixed effects).
- **Weights.** In each province the other municipalities are reweighted to weigh
  as much as its concurrent ones, so every estimate describes the electors of the
  concurrent municipalities. Elector-weighted estimates are the headline, because
  the quorum counts electors; unweighted ones count municipalities.
- **From comparisons to groups.** The effect on turnout is the complier share.
  The effects on YES, NO and blank ballots split it; the compliers' YES share is
  the two-stage least squares of YES votes on valid votes, instrumented by the
  mayoral election. The regular voters' share is what remains in the concurrent
  municipalities.
- **Inference.** 999 bootstrap resamples of municipalities, which recompute the
  weights, the regressions and the ratios; resampling provinces as a check. The
  five 2022 questions pooled are the planned primary summary; every question is
  reported.
- **Scenario.** The decliners' votes are bounded (all NO or all YES). A Bayesian
  multilevel model, fitted in the concurrent municipalities (Gibbs sampler,
  checked against Stan), predicts the effects of a mayoral election everywhere.

| Validity | Main threats | Our answer |
|---|---|---|
| Statistical conclusion | Spatial correlation; five related questions; ratios of estimates | Bootstrap over municipalities and provinces; one primary summary, every question reported; strong first stage (robust *F* = 1,729) |
| Internal | The electoral calendar is not random; mayoral campaigns may sway regular voters; Q1 also concerned mayors | First differences within province; pretests and removed treatment; the calendar alone as instrument; single-candidate races; results without Q1 |
| Construct | Compliers are one kind of abstainer; the shortfall is a net difference between two electorates | Stated explicitly; 2020 as a no-quorum benchmark; bounds conditional on reading the shortfall as refusals |
| External | Concurrent municipalities are larger and more southern; compliers of other elections may differ; one country | Estimates describe their electors; 2009 provincial runoffs; the shortfall recurs in 2009 and 2025 |

## Repository guide

```
Referendum-IV/
├── data/
│   ├── raw/             files as downloaded, never edited; MANIFEST.csv gives source and fingerprint of each
│   └── processed/       datasets built by scripts/02_build_panel.R
├── scripts/             the analysis, numbered in the order to run them
│   ├── helpers/         shared functions: reading ZIPs, estimation, Bayesian model, figure style
│   └── stan/            the Bayesian model in Stan (used only to check the sampler)
├── output/
│   ├── figures/         every figure of the report and SI (PDF and PNG)
│   └── tables/          every result, as CSV
├── paper/
│   ├── report/          the report and SI Appendix: PDFs, LaTeX sources, tables, word count
│   └── abstract.pdf     the project proposal of 10 November 2026
├── presentation/final/  the slides and the scripts that draw their figures and tables
└── docs/PROJECT_LOG.md  what we did at each step, and why
```

| Script (in `scripts/`) | What it does |
|---|---|
| `00_special_statute_2020.py`, `00b_special_statute_2022.py` | List the special-statute municipalities that voted on 20–21 Sep 2020 and 12 Jun 2022, from official regional sources (outputs committed) |
| `01_check_raw_data.R` | Checks every raw file against its fingerprint in `data/raw/MANIFEST.csv` |
| `02_build_panel.R` | Reads every raw file, matches municipalities to ISTAT codes, attaches covariates, builds the panel |
| `03_descriptives.R` | The referendums at a glance, balance, event study, Figure 1 |
| `04_main.R` | Table 1 (compliers and regular voters), OLS against 2SLS, the shortfall, Figure 2 |
| `05_robustness.R` | Other specifications, sensitivity to pre-existing differences, groups of municipalities, 2009 and 2025 |
| `05b_replication_ac.R` | Replication of Armillei & Cavallotti (2021), placebo, bridge to our estimate |
| `06_bounds_bayes.R` | Bounds, the Bayesian scenario and its checks, full turnout |
| `07_figures.R` | Figures 3 and 4, and the column-width versions of Figures 1 to 4 |

Each script starts with a plain-language description of what it reads, does and
writes. `data/processed/panel_codebook.csv` describes every panel variable, and
`output/tables/data_verification.csv` logs row counts, match rates and checks
from the last build.

## How to reproduce

**Requirements.** R ≥ 4.3 with `data.table`, `fixest`, `readxl`, `ggplot2`,
`patchwork`, `stringi`, `jsonlite`, `curl`, `foreign`, `posterior`, `digest`
(and `sf` for the maps in the slides). `cmdstanr` with CmdStan is optional: it
runs the Stan check in `06_bounds_bayes.R`, which is skipped without it. Python 3
(standard library) and `pdftotext` (poppler) for the two `00_` scripts. A LaTeX
distribution with `latexmk`. No API keys are needed.

**Analysis.** Run from `scripts/`, in order. Random seeds are fixed (`20261104`),
so a fresh copy reproduces every output file.

```sh
cd scripts
Rscript 01_check_raw_data.R     # seconds: every raw file unchanged?
Rscript 02_build_panel.R        # about one minute: data/processed/
Rscript 03_descriptives.R       # seconds
Rscript 04_main.R               # about two minutes
Rscript 05_robustness.R         # about five minutes
Rscript 05b_replication_ac.R    # about two minutes
Rscript 06_bounds_bayes.R       # 15 to 30 minutes
Rscript 07_figures.R            # seconds
```

**Report and slides.** The PDFs are committed, so nobody needs LaTeX to read
them. To rebuild:

```sh
cd paper/report && Rscript make_tables.R && latexmk supplement.tex && latexmk main.tex && ./wordcount.sh
cd presentation/final && Rscript make_slide_figures.R && Rscript make_slide_tables.R && latexmk -pdf slides.tex
```

The report uses the 2025 PNAS template from Overleaf, which is not
redistributed here: place its files in `paper/pnas-template/` (see
[`paper/report/README.md`](paper/report/README.md)).

## Data

All sources are public. [`data/raw/MANIFEST.csv`](data/raw/MANIFEST.csv) lists
every raw file: who publishes it, the page it was downloaded from, how it is
stored and its SHA-256 fingerprint; `Rscript 01_check_raw_data.R` confirms that
every file is unchanged.

| Source | What we use | Where |
|---|---|---|
| Ministry of the Interior, **Eligendo** open data | Referendum results by municipality (2009, 2011, April and December 2016, 2020, 2022, 2025, 2026); municipal elections 2009–2025; provincial 2009, European 2019 and regional 2020 elections; Chamber of Deputies 2018 | <https://elezionistorico.interno.gov.it/eligendo/opendata.php> |
| Regional governments | Special-statute municipalities that voted on 20–21 Sep 2020 (Trentino-Alto Adige, Valle d'Aosta, Friuli-Venezia Giulia) and on 12 Jun 2022 (Sicily, Friuli-Venezia Giulia) | official documents, linked in the manifest |
| ISTAT | Municipality codes and changes; population by age; altitude and area; boundaries on 1 Jan 2020; census education | <https://www.istat.it>, <https://demo.istat.it>, <https://esploradati.istat.it> |
| Ministry of Economy and Finance | Taxable income (IRPEF) by municipality, 2019 and 2021 | <https://www1.finanze.gov.it/finanze/analisi_stat/public/index.php?search_class%5B0%5D=cCOMUNE&opendata=yes> |
| Ministry of the Interior | Circular 62/2022: refused ballots are not counted among voters | cited in the report |

**Notes on the data.**

- **No ISTAT codes in Eligendo.** Municipalities are matched by name to ISTAT
  codes (7,901 of 7,903); renamed municipalities are linked through the code.
- **2025 and 2026 come at two levels.** Use the municipality-level files
  (`LivComune`): the 2026 polling-station file misses 21 municipalities in the
  province of Palermo.
- **Special-statute regions** run their own municipal elections, which are not
  in the Ministry's files; the municipalities that voted on referendum day come
  from the official regional lists.
- **Large text files are stored as `.zip`** and read without unzipping by
  `scripts/helpers/read_zip.R`. Keep ISTAT codes as text so leading zeros
  survive.
- **Castelguidone** had a single mayoral voter in 2022 (one list, boycotted); it
  is left out of the municipality-level analysis of the shortfall.

The raw data belong to their publishers and are redistributed for
reproducibility under their terms. No licence has been chosen yet for the code
and text.

## Team

| Part of the report and presentation | Written and presented by |
|---|---|
| Introduction and literature review | Georgina Margaret Smiles |
| Data | Tommaso Maria Bertolusso |
| Empirical setting, methodology and results | Nicola Aldieri |
| Validity: threats and strengths | Pietro De Giosa |
| Limitations | Tommaso Maria Bertolusso |
| Discussion and conclusion | Francesco Litterio |

Each member drafted their part. Nicola joined the parts into the report, wrote
the abstract and the statement on data, code and AI, and formatted it; Georgina
proofread it.

## Use of generative AI

We used Claude Code (Anthropic; Claude Opus 5.5 and Sonnet 5.5) to search the
literature; to write and debug the analysis code; to locate data sources and
check downloads against the official files; to discuss alternative
specifications and validity threats (the group chose among them); to draft and
edit text (the proposal, the report, the SI, the slides, this README and the
group's study material); and to check references against publisher records and
factual claims against official sources. ChatGPT (OpenAI; 6.1-Sol, Ultra) reviewed the draft
report and supplement independently; every point was checked against the code
before anything changed. All numbers come from our scripts, the group checked
references and factual claims against the original sources, and the report
includes the disclosure the course guidelines require.

## How to cite

Aldieri N., Bertolusso T. M., De Giosa P., Litterio F., Smiles G. M. (2026).
*The Silent Majority? Concurrent Elections and Abstainers' Preferences in
Italian Quorum Referendums.* Group project, 20886 Foundations of Social
Sciences, Bocconi University. <https://github.com/nicolaaldieri/Referendum-IV>

The proposal-stage package (a first version of the data and estimates, now
superseded) and the group's working drafts are kept in the tag
[`preliminary-analysis`](https://github.com/nicolaaldieri/Referendum-IV/tree/preliminary-analysis).

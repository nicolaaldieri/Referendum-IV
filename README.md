# The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums

*An instrumental-variable analysis with Bayesian hierarchical pooling.*

Group project for **20886 Foundations of Social Sciences – Module I** (Empirical
Research Methods and Data Analysis), MSc in Economic and Social Sciences, Bocconi
University, A.Y. 2026–2027. **Group 13, Class 21.** Option 2: a quasi-experimental
study on existing data.

> **Status (last updated 14 Nov 2026):** abstract done; preliminary analysis done
> (see [`preliminary analysis/`](preliminary%20analysis/)); final pipeline in
> `scripts/` not started yet. Next milestone: TA meeting with first results.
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
| ISTAT | Population by age (heterogeneity, weights) | <https://demo.istat.it> | CC BY 4.0 |
| MEF | Taxable income (IRPEF) by municipality | <https://www1.finanze.gov.it/finanze/analisi_stat/> | open data |
| GeoNames | Municipal coordinates (maps) | <https://download.geonames.org/export/dump/> (`IT.zip`) | CC BY 4.0 |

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

**Already in `data/raw/`:** referendums of Apr 2016, Sep 2020, Jun 2022, Jun 2025
and Mar 2026.

**Still to add:**

- the 2009, 2011 and Dec 2016 referendums;
- municipal elections and Chamber 2018;
- the ISTAT and MEF covariates.

`preliminary analysis/scripts/01_download.R` already downloads every Eligendo
file listed above into `preliminary analysis/data/raw/`.

## Repository structure

```
final project/
├── README.md                 this file
├── .gitignore
├── data/
│   ├── raw/                  files as downloaded, never edited by hand
│   └── processed/            datasets built by scripts (do not edit by hand)
├── scripts/                  final analysis pipeline (numbered, run in order)
├── output/                   figures and tables produced by scripts/
├── paper/                    abstract (abstract.tex/.pdf); final report and slides go here
└── preliminary analysis/     frozen proposal-stage package (see its own README)
```

`preliminary analysis/` is a reference snapshot. Do not develop in it; port and
improve its code in `scripts/`.

**Planned scripts** (update as they are written):

| Script | Purpose | Status |
|---|---|---|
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
- Python 3, standard library only, for a ZIP-extraction helper.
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
- [ ] Download the missing raw files (2009, 2011, Dec 2016, *comunali*, Chamber 2018, ISTAT, MEF)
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
- **Open decisions for the group:**
  - Should raw public data be committed? It is about 89 MB in total and the
    largest file is 20 MB.
  - Should `data/raw/` keep copies of files already in
    `preliminary analysis/data/raw/`?
  - Should the dropped weather files stay in the repository?

## Use of generative AI

Generative AI (Claude, by Anthropic) was used for:

- literature search;
- drafting the abstract and the preliminary report;
- writing and debugging the R code;
- this README.

All numbers come from our scripts, and the group checks references and factual
claims against the original sources. The final report will include a disclosure
statement as the guidelines require. *Add each new substantive use here.*

## Changelog

Add a line, newest first, whenever something substantive changes.

- **2026-11-14** — README and `.gitignore` added; repository initialised.
- **2026-11-10** — Abstract finalised (`paper/abstract.tex`).
- **2026-11-08** — Group chose the referendum IV project; preliminary analysis completed.

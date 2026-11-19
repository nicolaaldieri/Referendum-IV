# The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums

*An instrumental-variable analysis with Bayesian hierarchical pooling.*

Group project for **20886 Foundations of Social Sciences – Module I** (Empirical
Research Methods and Data Analysis), MSc in Economic and Social Sciences, Bocconi
University, A.Y. 2026–2027. **Group 13, Class 21.** Option 2: a quasi-experimental
study on existing data.

> **Status (last updated 19 Nov 2026):** Stages 1 to 4 done (see
> [Results so far](#results-so-far)). Stage 5: the plan of the report is in
> [`paper/outline.md`](paper/outline.md). At the meeting of 19 Nov we split the
> writing (see [Team](#team)); the slides used at the meeting are in
> [`presentation/briefing_slides.pdf`](presentation/briefing_slides.pdf). Next: each
> of us drafts their part; Nicola joins and formats the report, Georgina proofreads;
> then the final slides. TA meeting on 24 Nov, 10:00.
> *Update this line every time the project moves forward.*

**New to the project, or preparing the presentation?** Read
[`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md): what we did at each step, and why.

---

## Contents

1. [The idea in one paragraph](#the-idea-in-one-paragraph)
2. [Team](#team)
3. [Research question and hypotheses](#research-question-and-hypotheses)
4. [Research design](#research-design)
5. [Results so far](#results-so-far)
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
this quorum. We ask who the abstainers are: people who are **indifferent**, or
people who are **opposed**. Because municipal councils follow five-year cycles,
some municipalities elect their mayor **on the same day** as a national
referendum, which brings many extra people to the polling station at no extra
cost. We observe two things there. First, the extra referendum voters (the
*compliers*) show how passive abstainers vote once voting is free, and we compare
them with people who vote anyway (*regular voters*). Second, some people vote for
mayor and **decline the referendum ballot** (*decliners*): they abstain on
purpose, and a declined ballot does not count toward the quorum. In June 2022
about 15% of mayoral voters declined. In the September 2020 constitutional
referendum, which had no quorum, 0.2% did.

## Team

Agreed at the group meeting of 19 November 2026. The same split holds for writing
the report and for the **final presentation** (30 Nov to 3 Dec, 12 minutes, every
member speaks), in speaking order.

| Order | Part (report sections) | Writes and presents |
|---|---|---|
| 1 | Introduction and literature review | Georgina Margaret Smiles |
| 2 | Data | Tommaso Maria Bertolusso |
| 3 | Empirical setting, methodology and results | Nicola Aldieri |
| 4 | Validity: threats and strengths | Pietro De Giosa |
| 5 | Limitations | Tommaso Maria Bertolusso |
| 6 | Discussion and conclusion | Francesco Litterio |

**How the report comes together.** Each of us drafts their part from
[`paper/outline.md`](paper/outline.md). Nicola joins the parts into the final report,
writes the abstract and the "Data, code and use of AI" statement, and formats it;
Georgina then proofreads the whole report. Once the report is complete, we prepare
the final presentation slides.

Every member must be able to answer questions on any part (course
rule), so the split sets who *leads* a part, not who *knows* it.

## Research question and hypotheses

**Research question.** When a turnout quorum lets opponents win by staying home,
who are the abstainers: the indifferent or the opposed?

**Three groups** among the people a mayoral election brings to the polling
station on referendum day:

| Group | What they do | What they tell us |
|---|---|---|
| Regular voters | Vote in the referendum anyway | The benchmark |
| Compliers | Vote in the referendum only because they are already there | How passive abstainers vote when voting is free |
| Decliners | Vote for mayor and refuse the referendum ballot | How many abstain on purpose |

| | Hypothesis | Test |
|---|---|---|
| **H1** (relevance) | A mayoral election on referendum day raises referendum turnout | First stage |
| **H2** (deliberate abstention) | Under a quorum a sizeable share of local-election voters decline the referendum ballot; without a quorum almost none do | Ballot refusal in 2009, 2022, 2025 (quorum) against 2020 (no quorum) |
| **H3** (selection) | Under a quorum compliers are less favourable to YES than regular voters; without a quorum there is no such gap | Complier and regular-voter YES shares, 2022 against 2020 |
| **H4** (outcome) | Would YES have won at higher turnout? Two-sided | Bounds: decliners counted as all NO and as all YES; Bayesian probability that the quorum is met and that YES wins |

## Research design

**What we decided** (15 Nov 2026):

| Decision | Choice |
|---|---|
| Headline | "Who abstains under a quorum: the indifferent or the opposed?" |
| Main model | First difference with province fixed effects; event study over seven referendums as the pre-trend test |
| Ballot refusal | Second main result, with bounds |
| Bayesian part | One job: the probability that each question would have passed, under each bounding assumption |
| Bayesian model (17 Nov) | Municipalities nested in provinces (partial pooling); referendum turnout measured in 2011 and December 2016, not April 2016 (regression to the mean) |
| Episodes | Complier estimates for 2022 and 2020 in the text; ballot refusal for 2009, 2020, 2022 and 2025; complier estimates for 2009 and 2025 in the supplement |
| Weighting | Unweighted and elector-weighted side by side; elector-weighted is the headline |
| Sample | Ordinary-statute regions; special-statute regions as robustness |
| Drafting (19 Nov) | Each member drafts their part from [`paper/outline.md`](paper/outline.md) (see [Team](#team)); Nicola joins, formats and writes the abstract and AI statement; Georgina proofreads; then the final slides |
| Paper (17 Nov) | Title kept; official PNAS template; sections: Abstract, Keywords, Introduction (with institutional background and policy relevance), Literature review, Data, Methodology, Results, Discussion, Validity, Limitations, Conclusion, References |
| Paper format (18 Nov) | PNAS research-report template from Overleaf (2025), set to look like the course's PNAS-format reports of past years (orange title and headings, Helvetica, two equal columns from page 1, no logo; see the outline); no Significance box; no "Introduction" heading, as PNAS asks; slides in a later step |
| Data access (18 Nov) | `data/raw/MANIFEST.csv` lists every raw file with its official source and a SHA-256 fingerprint; `scripts/01_check_raw_data.R` confirms the files are unchanged |

**How each piece is estimated.**

- **Unit.** Municipality × referendum × question. The main sample is the 6,496
  ordinary-statute municipalities present in all six referendums from 2016 to
  2026.
- **Instrument.** A mayoral election on referendum day: 753 municipalities in
  June 2022 and 606 in September 2020 (ordinary-statute regions).
- **Complier preferences.** Each municipality is compared with itself in an
  earlier referendum that had no local election (April 2016 for 2022, December
  2016 for 2020), with province fixed effects. The effect on turnout is the
  complier share. The effects on YES, NO and blank ballots per elector split the
  compliers, and their ratio is the complier YES share. The regular voters' share
  is what remains.
- **Ballot refusal.** Local-election voters minus referendum voters, as a share
  of local-election voters. The two elections have slightly different electorates
  (EU residents, Italians abroad); the 2020 value of 0.2% bounds that difference.
- **Bounds.** The YES share among everyone brought to the polling station, with
  decliners counted as all NO and as all YES. For full turnout we report how
  unfavourable the still-absent electors would have to be for YES to lose.
- **Would the referendums have passed? (Stage 4).** Three steps, from the
  fewest assumptions to the most: (1) in the municipalities that elected a mayor,
  observed counts with the decliners counted as all NO and as all YES; (2)
  *universal concurrency*, a mayoral election everywhere, predicted by a
  Bayesian multilevel model; (3) full turnout, through the breakdown value.
- **Bayesian model.** For every municipality without a mayoral election it
  predicts the extra voters, YES and NO votes and decliners a mayoral election
  would have brought, from the effects measured in the 744 concurrent
  municipalities. Predictors: area × size, the municipality's own last mayoral
  turnout, its habitual referendum turnout (the average of the June 2011 and
  December 2016 referendums), and its province (partial pooling: provinces
  with few concurrent municipalities borrow strength from the others). Gibbs
  sampler, checked against the same model in Stan. It gives the probability that
  the quorum is met and that YES wins, under each assumption about the decliners.
  Size enters because the effect is smaller in the cities of the North and Centre;
  own mayoral turnout, because it is the best guide to how many people a mayoral
  election would bring out; referendum turnout, because where many already vote
  in referendums there are fewer people left to bring out. We do not use April
  2016 turnout for this: April 2016 is the starting point of the effects, so it
  would mix in regression to the mean.
- **Inference.** Heteroskedasticity-robust standard errors, province-clustered as
  robustness; bootstrap over municipalities for ratios. The five 2022 questions
  pooled are the primary outcome, fixed in advance.
- **Identification checks.** Balance; four pretests (2011, April 2016, December
  2016, 2020); removed treatment (2025, 2026); an instrument based on the
  predicted cycle (voted in June 2017); uncontested mayoral races; the no-quorum
  contrast.

**The four validity types**, as they will appear in the paper:

| Type | Main threats | Our answer |
|---|---|---|
| Statistical conclusion | Spatial correlation; five related questions; ratios of estimates | Robust and clustered errors; bootstrap; one primary outcome fixed in advance |
| Internal | Electoral cycle not random; mayoral campaigns may sway regular voters; runoff towns are selected | First differences; pretests; removed treatment; predicted-cycle instrument; uncontested races; no-quorum contrast |
| Construct | Compliers are passive abstainers only; refusal compares two electorates; "deliberate" is not provably "strategic" in aggregate data | Stated explicitly; 2020 as placebo; bounds, not point claims |
| External | Concurrent municipalities are smaller and more southern; one country | Elector weights; refusal replicated in 2009 and 2025; other quorum countries discussed |

**Paper structure** (3,000 words at most): abstract 190; introduction 400;
literature review 220; data 270; methodology 470; results 640; discussion 230;
validity 250; limitations 105; conclusion 80; data, code and AI statement 65. Three
figures (event study; ballot refusal; would the referendums have passed) and one
table (main estimates). Everything else goes in the supplement. Section by
section, with the numbers to use and where they come from:
[`paper/outline.md`](paper/outline.md).

## Results so far

From Stages 2 to 4 (`scripts/03_descriptives.R` to `06_bounds_bayes.R`), on the
main sample of 6,496 municipalities.

**1. A mayoral election on referendum day raises turnout sharply (H1).**
Differences between concurrent and other municipalities are close to zero in
every other referendum, before and after.

![Figure 1: event study](output/figures/fig1_event_study.png)

**2. Under a quorum, compliers are less favourable to YES than regular voters;
without a quorum they are not (H3).** Standard errors in brackets.

| | June 2022 (quorum), weighted | June 2022, unweighted | Sept 2020 (no quorum), weighted | Sept 2020, unweighted |
|---|---|---|---|---|
| Concurrent municipalities | 744 | 744 | 604 | 604 |
| Effect on turnout = share of compliers (points) | 37.1 (0.7) | 38.9 (0.5) | 18.9 (0.7) | 24.1 (0.5) |
| Complier YES share | 57.5% (0.6) | 60.8% (0.5) | 77.8% (2.5) | 72.8% (1.0) |
| Regular-voter YES share | 68.8% (1.2) | 71.4% (0.5) | 70.4% (0.9) | 72.7% (0.4) |
| Gap (points) | −11.3 (1.5) | −10.6 (0.9) | +7.4 (3.3) | +0.1 (1.3) |
| 95% interval of the gap | −13.6 to −7.7 | −12.1 to −8.9 | −0.7 to +11.8 | −2.3 to +2.8 |
| Compliers casting a blank or invalid ballot | 21% | 25% | 7% | 9% |

"Weighted" counts every elector the same and is our headline; "unweighted"
counts every municipality the same. The 2022 gap minus the 2020 gap is −18.7
points weighted (s.e. 3.5) and −10.7 unweighted (s.e. 1.6).

**3. Under a quorum, about one local-election voter in seven declines the
referendum ballot; without a quorum almost nobody does (H2).** These are counts,
not estimates.

| Referendum | Local election the same day | Municipalities | Local voters | Declined the referendum ballot |
|---|---|---|---|---|
| June 2009, quorum | Municipal or provincial runoff | 1,675 | 6.73 million | 16.3% |
| June 2022, quorum | Municipal first round | 753 | 3.74 million | 14.9% |
| June 2025, quorum | Municipal runoff | 13 | 0.24 million | 14.6% |
| September 2020, no quorum | Municipal first round | 606 | 3.10 million | 0.2% |

![Figure 2: ballot refusal and the four groups of electors](output/figures/fig2_ballot_refusal.png)

In June 2022, of every 100 electors where a mayor was being elected, 14 were
regular voters, 37 compliers, 9 decliners and 40 did not come.

**4. The 2022 gap survives every check we ran (Stage 3).**

| Check | Gap, weighted | Gap, unweighted |
|---|---|---|
| Main estimate | −11.3 (1.5) | −10.6 (0.9) |
| Ten other specifications: range | −7.6 to −12.3 | −8.4 to −11.3 |
| Worst case for pre-existing differences | −3.5 | −6.3 |
| Seventeen groups of municipalities: range | −3.4 to −16.6 | −6.2 to −15.9 |
| Towns with a single mayoral candidate (no local campaign) | −6.1 (2.7) | −6.4 (2.1) |

The other specifications change the baseline referendum, the fixed effects, the
clustering, the sample (regular calendar only, no mergers, small towns, Sardinia
added) and the instrument (the electoral calendar alone). All compare
municipalities within the same province or region; with no such restriction the
gap is larger (−14.9 and −19.1), but that comparison is not credible. "Worst case" assumes
that the largest difference seen in any referendum without a mayoral election
was also hiding in June 2022, in the least favourable direction.

**5. The same gap appears in the other two quorum referendums.**

| Referendum, local election | Concurrent municipalities | Gap, weighted | Gap, unweighted |
|---|---|---|---|
| June 2025, mayoral runoffs | 13 | −20.7 (3.0) | −18.9 (5.5) |
| June 2009, mayoral runoffs | 66 | −8.4 (1.1) | −12.5 (1.0) |
| June 2009, provincial runoffs | 1,516 | −9.9 (2.5) | −11.6 (3.6) |

Runoffs happen only where the first round was close, so these comparisons are
weaker than 2022. They are supporting evidence.

**6. In 2020, without a quorum, there is no robust gap.** Across eleven
specifications and two weightings the 2020 gap ranges from −3.5 to +12.8 points,
and changes sign with the baseline referendum and the weighting. It is never as
negative as the 2022 gap.

**7. The closest paper is replicated and reconciled.** Armillei & Cavallotti
(2021) compare municipalities within the single year 2020, with controls.

| | Their Table 2 | Their regression on our data |
|---|---|---|
| Turnout (points) | +24.25 (0.53) | +24.48 (0.52) |
| YES share (points) | −0.96 (0.22) | −0.77 (0.23) |
| Blank ballots (points) | +1.99 (0.08) | +2.05 (0.09) |

- Their YES-share effect implies a complier gap of −1.2 points (s.e. 0.9), not
  far from zero.
- **Placebo:** their regression also "finds" that the 2020 mayoral election
  changed the results of December 2016: +1.0 points on turnout (s.e. 0.2), −0.4
  on the YES share (0.3). An election cannot affect a vote held four years
  earlier, so their controls leave some pre-existing differences in.
- Once each municipality is compared with itself, the YES-share effect falls to
  −0.3 (0.3) and the gap to +0.4 (1.4), which is our estimate.
- We count 952 municipalities voting for mayor on 20–21 September 2020; they
  report 962 and the Tuttitalia tally gives 955. The differences are one
  municipality each in Abruzzo, Friuli-Venezia Giulia and Tuscany, plus seven we
  cannot trace.
- Their second design, a comparison across regional borders for *regional*
  elections, is a different treatment from ours. We decided not to replicate it
  and will say so in the paper.

**8. Ballot refusal is not explained by emigrants coming home to vote.** Italians
living abroad are on the municipal roll but vote in the referendum by post. Where
they are fewest (3% of the roll), 11.6% of local voters still declined in 2022;
in 2020 refusal was 0.1% there and 1.4% where they are most numerous. Refusal is
lower where the centre-right, which sponsored the 2022 questions, is stronger
(−4.5 points per standard deviation), and higher in smaller, poorer and older
municipalities.

**9. Would the 2022 referendums have passed with more voters? (H4, Stage 4).**
Three steps, from the fewest assumptions to the most. Turnout counts every
elector, abroad included; YES shares are of valid votes.

| | Turnout | Q1 | Q2 | Q3 | Q4 | Q5 |
|---|---|---|---|---|---|---|
| Actual vote, all of Italy and abroad | 20.5% | 53.1% | 55.4% | 73.3% | 71.3% | 71.6% |
| **Where a mayor was elected** (744 municipalities, observed) | 51.2% | 51.0% | 52.6% | 68.9% | 66.3% | 67.0% |
| … counting the decliners, all as NO | 60.0% | 42.5% | 43.6% | 57.1% | 54.8% | 55.4% |
| **A mayoral election everywhere**, decliners stay away (model) | 49.3% | 51.5% | 53.1% | 68.7% | 66.1% | 66.7% |
| … decliners take the ballot, all vote NO | 57.7% | 42.9% | 44.2% | 57.1% | 54.8% | 55.4% |

![Figure 3: would the referendums have passed](output/figures/fig3_outcome.png)

- **Where a mayor was elected** nothing is estimated: turnout there was 51.2%,
  above the 50% threshold, and YES won all five questions. Counting every decliner as NO, Q1 and Q2 would
  lose and Q3 to Q5 would still win.
- **A mayoral election everywhere** ("universal concurrency"): turnout would
  have stopped at 49.3% (Q1; 95% interval 48.5 to 50.0). The probability of
  reaching the quorum is 0.02 to 0.04 depending on the question; YES wins all
  five among valid votes with probability 1.00. Had the decliners taken the
  ballot, turnout would have been 57.7%, and Q3 to Q5 would have passed even if
  every decliner voted NO.
- **Full turnout:** YES would lose Q3 to Q5 only if those who stayed home were
  less than 43% to 44% YES, far below the compliers' 61% to 64%. Q1 and Q2 are
  toss-ups: breakdown 48% to 49%, compliers 49% to 50%.
- **Checks** (Q1 turnout). Cities over 30,000 electors capped by their own
  mayoral turnout: 48.5%. A simple version without the model (average effects by
  area and size): 49.0%. Special-statute regions left as they were: 45.6%. The
  same model without province effects: 49.4%. A tighter or looser prior changes
  nothing. The same model fitted in Stan gives the same answers.
- **Why referendum turnout is measured in 2011 and December 2016.** April 2016
  is the starting point of the effects, so a municipality with an unusually high
  turnout that day shows a smaller change for that reason alone (regression to
  the mean). Its slope doubles when municipalities are compared within their
  province (−0.99, against −0.51 without province effects); the slope of the
  2011 and December 2016 average hardly moves (−0.67 and −0.63). The forecast
  itself barely changes: 49.4% with April 2016. Only April 2016 without province
  effects gives more, 49.7%, with a probability of reaching the quorum of 0.16
  to 0.20.
- **What it means.** With a mayoral election everywhere, the deliberate
  abstainers would have been pivotal: by refusing the ballot they would have kept
  turnout below the quorum, and three questions would have failed that would have
  passed had they voted against them. This is the "no-show paradox" of turnout
  quorums that theory predicts. In the actual vote, with 20.5% turnout, the
  quorum was out of reach whatever the decliners did.

**What to keep in mind.**

- **The comparison is good but not perfect.** Before 2022 the two groups differ
  by at most 0.5 points, and after 2022 by at most 1.3, against effects of 37
  points on turnout and 8 on the YES share. With 6,496 municipalities even such
  small differences are sometimes statistically detectable. In the worst case
  they shrink the gap to −3.5 points; they do not remove it.
- **2020 is the weaker leg.** The honest statement is "no robust gap in 2020",
  not "exactly zero".
- **One oddity in the data:** in Castelguidone a single person voted in the 2022
  mayoral election (one outside list, boycotted). It stays in the estimates as a
  municipality with a scheduled election and is left out of the
  municipality-level analysis of ballot refusal.
- **On two of the five 2022 questions compliers split almost evenly** (49% and 50%
  YES when weighted), before counting the decliners.
- **Ballot-refusal figures average over a referendum's questions.** Earlier notes
  used the first question only (17.2% for 2009, 14.8% for 2022).
- A rainfall instrument was tested in the preliminary analysis and dropped: its
  effect on turnout is too weak.
- **Universal concurrency is a scenario, not an observation.** It assumes that
  municipalities without a mayoral election would have reacted like similar ones
  that had one. The decliners' vote is never observed: hence bounds.
- **Sicily and Friuli-Venezia Giulia** run their own municipal elections, which
  are not in the Ministry's files. Which of their municipalities voted for mayor
  in June 2022 is inferred from the turnout jump against April 2016: the rule is
  right for 98.5% of the municipalities where we know the answer, and finds 119 in
  Sicily and 33 in Friuli-Venezia Giulia against 120 and 33 officially (checked on
  18 Nov against the regional decree calling the Friuli-Venezia Giulia elections
  and the list of Sicilian municipalities that voted).
- **A refused ballot is not counted toward the quorum.** The Ministry of the
  Interior's instructions to polling stations for 12 June 2022 (Circular 62/2022,
  section G) say that electors who refuse the ballots "non dovranno essere
  conteggiati tra i votanti" (must not be counted among the voters), separately
  for each vote held that day.

## Data

All sources are public. Downloaded files are kept unmodified in `data/raw/`.

**Where each file comes from, and proof that it is unchanged.**
[`data/raw/MANIFEST.csv`](data/raw/MANIFEST.csv) lists every raw file: who
publishes it, the official page it was downloaded from, how we stored it, and its
fingerprint (SHA-256 checksum, a code that changes completely if even one
character of the file changes). `Rscript 01_check_raw_data.R` (from `scripts/`)
recomputes the fingerprints and confirms that every file is exactly as listed.
These are the data-access instructions the guidelines ask for. After adding or
replacing a raw file, run `Rscript 01_check_raw_data.R --write` and fill in the
new file's source in the manifest.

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
│   │   ├── MANIFEST.csv      every raw file: source, how stored, fingerprint
│   │   ├── referendum/       referendum results by municipality (2009–2026)
│   │   ├── municipal/        municipal (mayoral) elections; special-statute 2020 sources
│   │   ├── provincial/       provincial elections 2009
│   │   ├── regional/         regional elections 2020
│   │   ├── european/         European elections 2019
│   │   └── covariates/       population, income, education, geography, boundaries,
│   │                         Chamber 2018, ISTAT code changes
│   └── processed/            datasets built by scripts (do not edit by hand)
├── scripts/                  final analysis pipeline (numbered, run in order)
│   ├── helpers/              shared functions (reading ZIPs, estimation, Bayesian model, figure style)
│   ├── stan/                 the Bayesian model in Stan (check only)
│   └── checks/               checks that are not part of the pipeline
├── output/                   figures and tables produced by scripts/
├── docs/                     PROJECT_LOG.md: what we did at each step, and why
├── paper/                    abstract (abstract.tex/.pdf); outline.md, the plan of the report
├── presentation/             briefing_slides.pdf: the whole project, slides of the 19 Nov meeting
└── preliminary analysis/     frozen proposal-stage package (see its own README)
```

`preliminary analysis/` is a reference snapshot. Do not develop in it; port and
improve its code in `scripts/`.

**Scripts** (update as they are written):

| Script | Stage | Purpose | Status |
|---|---|---|---|
| `00_special_statute_2020.py` | – | Lists the special-statute municipalities that voted on 20–21 Sep 2020, from official sources (Python; needs `pdftotext`) | done |
| `01_check_raw_data.R` | 5 | Checks every raw file against its fingerprint in `data/raw/MANIFEST.csv` (the data-access instructions); `--write` updates the manifest after adding a file | done |
| `02_build_panel.R` | 1 | Reads every raw file, harmonises municipality ids, attaches ISTAT codes and covariates, builds the panel | done |
| `helpers/estimation.R` | 2 | The estimation tools shared by scripts 03 to 06, explained in plain words | done |
| `helpers/plot_style.R` | 2 | One look for every figure | done |
| `checks/check_against_preliminary.R` | 2 | Confirms the new code returns the preliminary estimates on the same municipalities | done |
| `03_descriptives.R` | 2 | Referendums at a glance, balance, event study (Figure 1) | done |
| `04_main.R` | 2 | Complier estimates (Table 1), quorum contrast, ballot refusal and the four groups (Figure 2) | done |
| `05_robustness.R` | 3 | Other specifications, sensitivity to pre-existing differences, groups of municipalities, who declines, 2009 and 2025 | done |
| `05b_replication_ac.R` | 3 | Armillei & Cavallotti (2021): replication, placebo, bridge to our estimate | done |
| `06_bounds_bayes.R` | 4 | Would the referendums have passed: bounds where a mayor was elected, universal concurrency (Bayesian model), full turnout (Figure 3) | done |
| `helpers/bayes.R` | 4 | The Bayesian model and its Gibbs sampler, explained in plain words | done |
| `stan/effects_model.stan` | 4 | The same model in Stan, used only to check the sampler | done |

**Built datasets** in `data/processed/` (rebuild with `Rscript 02_build_panel.R`
from `scripts/`, about one minute):

| File | Content |
|---|---|
| `panel.csv.gz` | The analysis panel: one row per municipality × referendum × question, all regions, 2009–2026. Use `ordinary == 1 & balanced == 1` for the main sample. |
| `panel_codebook.csv` | One line per panel variable |
| `referendum_long.csv.gz` | Referendum results as read from the raw files |
| `local_elections.csv.gz` | Municipal and provincial elections, one row per municipality and round |
| `special_statute_comunali_20200920.csv` | Built by `00_special_statute_2020.py` |

`output/tables/data_verification.csv` logs row counts, match rates and checks from
the last build. Read `istat` as text so leading zeros survive.

**Results** in `output/` (rebuild with scripts 03 to 06):

| File | Content |
|---|---|
| `tables/main_estimates.csv` | Table 1: compliers and regular voters, by question and weighting |
| `tables/quorum_contrast.csv` | The 2022 gap, the 2020 gap and their difference |
| `tables/ballot_refusal.csv` | Ballot refusal in the four referendums |
| `tables/decomposition.csv` | Regular voters, compliers, decliners and absent electors |
| `tables/event_study.csv`, `event_study_pretests.csv` | Every event-study coefficient; joint tests of the pretests |
| `tables/balance_2022.csv`, `balance_2020.csv` | Concurrent against other municipalities before the referendum |
| `tables/referendums_overview.csv` | The eight referendums at a glance |
| `tables/raw_means_by_group.csv` | Raw averages of turnout and YES share in each referendum, by group of municipalities |
| `tables/check_reproduction.csv` | New code against preliminary estimates |
| `tables/robustness_2022.csv`, `robustness_2020.csv` | The gap under other specifications |
| `tables/sensitivity_pretests.csv` | The 2022 gap if pre-existing differences were hiding in it |
| `tables/heterogeneity_2022.csv` | The gap in seventeen groups of municipalities |
| `tables/other_quorum_referendums.csv` | Complier estimates for 2009 and 2025 |
| `tables/who_declines_2022.csv`, `ballot_refusal_by_electors_abroad.csv` | Where ballot refusal is higher; the electors-abroad check |
| `tables/replication_ac_*.csv` | Replication of Armillei & Cavallotti (2021): their table, placebo, bridge |
| `tables/h4_bounds_concurrent.csv` | Where a mayor was elected: turnout and YES shares with the decliners counted as all NO and as all YES |
| `tables/h4_universal_concurrency.csv` | A mayoral election everywhere: national turnout, YES shares and probabilities, main model and six checks |
| `tables/h4_full_turnout.csv` | Full turnout: the breakdown value against the compliers' YES share |
| `tables/h4_special_statute.csv` | Which municipalities voted for mayor in Sicily and Friuli-Venezia Giulia, and how well the rule works |
| `tables/bayes_*.csv` | The Bayesian model: coefficients (main model, and the versions without province effects and with April 2016 turnout), convergence, the Stan check, the prior check |
| `figures/fig1_event_study`, `fig2_ballot_refusal`, `fig3_outcome` | The paper's three figures (PDF and PNG) |
| `figures/figS_*` | Supplementary figures: 2020 event study, raw averages, compliers by question, robustness, groups |

## How to reproduce

**Requirements**

- R ≥ 4.3 with these packages: `data.table`, `fixest`, `readxl`, `ggplot2`,
  `patchwork`, `stringi`, `jsonlite`, `curl`, `foreign`, `posterior`, `digest`.
  `cmdstanr` (with CmdStan) is optional and only used for the Stan check in
  `06_bounds_bayes.R`; without it the script skips that check.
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

Run the scripts in numeric order from `scripts/`. Random seeds are fixed
(`20261104`); a rebuild from a fresh copy of the repository reproduces every output
file exactly.

```sh
cd scripts
python3 -I 00_special_statute_2020.py   # optional: its output is already committed
Rscript 01_check_raw_data.R             # a few seconds; every raw file unchanged?
Rscript 02_build_panel.R                # about one minute; writes data/processed/
Rscript 03_descriptives.R               # a few seconds; balance, event study, Figure 1
Rscript 04_main.R                       # about two minutes; Table 1, Figure 2
Rscript 05_robustness.R                 # about eight minutes; robustness, groups, 2009 and 2025
Rscript 05b_replication_ac.R            # about two minutes; replication of the closest paper
Rscript 06_bounds_bayes.R               # 15 to 25 minutes; would the referendums have passed, Figure 3
Rscript checks/check_against_preliminary.R   # optional check
```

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
- **Comment the code for the whole group.** Each script starts by saying in plain
  words what it does, and each section says what it is for.
- **Keep this README current:** the status line, the scripts table, the roadmap
  checkboxes and the changelog. Add an entry to `docs/PROJECT_LOG.md` whenever a
  pull request is merged.

## Roadmap and deadlines

| Date | Milestone |
|---|---|
| 10 Nov 2026 | Abstract (≤ 15 lines / 300 words) — `paper/abstract.pdf` |
| 24 Nov 2026, 10:00 | TA appointment (one per group), with the Stage 2 results |
| 29 Nov 2026 | Final report (PNAS style, ≤ 3,000 words), slides and code on Blackboard |
| 30 Nov – 3 Dec 2026 | Presentation (max 12 minutes; every member speaks) |

**Stages.** Each stage is a branch and a pull request, reviewed before merging.

| Stage | Content | Target dates | Status |
|---|---|---|---|
| 1 | Municipality panel | 16–17 Nov | done (15 Nov) |
| 2 | Main estimates and ballot refusal; TA meeting with these | 18–20 Nov | done (16 Nov); TA meeting to book |
| 3 | Robustness, sensitivity to the small pre-existing differences, heterogeneity, Armillei & Cavallotti replication, 2009 and 2025 | 17–22 Nov | done (16 Nov) |
| 4 | Bounds, counterfactuals, Bayesian model; outline of the paper | 23–24 Nov | done (17 Nov) |
| 5 | Paper, supplement, slides, access instructions | 18–28 Nov | in progress: outline with checked references and data access done (18 Nov); writing split agreed (19 Nov); report, then slides |

**To do**

- [x] Choose the project and write the abstract
- [x] Preliminary analysis and feasibility check
- [x] Download the raw data
- [x] Agree the design: headline, hypotheses, main model, validity plan (15 Nov)
- [x] Stage 1: build the panel with ISTAT codes, covariates and ballot-refusal counts
- [x] Assign presentation parts in the [Team](#team) table (15 Nov; new split for report and presentation agreed on 19 Nov)
- [x] Book the TA meeting: 24 Nov, 10:00
- [ ] Ask the TA: do tables, captions, references and the supplement count toward the 3,000 words; is the reframed headline fine
- [x] Stage 2: main estimates, event study, ballot refusal
- [x] Stage 3: robustness; sensitivity to pre-existing differences; groups; 2009 and 2025; replication of Armillei & Cavallotti (2021)
- [x] Decided (16 Nov): their border design for regional elections is not replicated. It is a different treatment from ours; the paper will say so
- [x] Stage 4: bounds and Bayesian model
- [x] Outline of the report for the group: [`paper/outline.md`](paper/outline.md) (17 Nov)
- [x] Choose the template: the official PNAS research-report template from Overleaf ("Template for preparing your research report submission to PNAS using Overleaf (2025)"); how to set it up is in [`paper/outline.md`](paper/outline.md), *Format and length*
- [x] Check every reference against the original and every factual claim against an official or reliable source (18 Nov; list in [`paper/outline.md`](paper/outline.md))
- [x] Cite the Ministry's own instructions for the rule that a declined ballot does not count toward the quorum: Circular 62/2022, section G
- [x] Check the official number of municipalities that voted for mayor on 12 June 2022 in Sicily (120) and Friuli-Venezia Giulia (33)
- [x] Data-access instructions: `data/raw/MANIFEST.csv` and `scripts/01_check_raw_data.R`
- [ ] Stage 5: report (all four validity types, AI disclosure, verified references), slides, rehearsal

## Related literature and contribution

**What is known.**

- **Concurrent elections raise turnout.** Cantoni, Gazzè & Schafer (2021, *EJPE*)
  and Armillei & Cavallotti (2021, BAFFI CAREFIN Working Paper 21164) show this for
  Italy.
- **Turnout shocks have been used to profile marginal voters.** Rienks, Allers &
  Jong-A-Pin (2025, *Public Choice*) study the 2018 Dutch referendum; see also
  Fowler (2015, *PSRM*), Bechtel, Hangartner & Schmid (2016, *AJPS*) and Kogan,
  Lavertu & Peskowitz (2018, *AJPS*).
- **Evidence on strategic abstention under quorums** is mostly theoretical, from
  the lab, or cross-national: Herrera & Mattozzi (2010); Aguiar-Conraria &
  Magalhães (2010); Aguiar-Conraria, Magalhães & Vanberg (2016); Hizen (2021). On
  the "no-show paradox" of turnout quorums: Côrte-Real & Pereira (2004).

**Closest paper.** Armillei & Cavallotti (2021) study only the 2020 referendum,
which had no quorum. They use cross-sectional OLS and a border RDD and report
reduced-form effects with no complier estimates. We replicated their main table,
showed that their specification picks up differences that predate 2020, and
reconciled their estimate with ours (see [Results so far](#results-so-far), point 7).

**Our contribution.** Using concurrent elections to profile marginal voters is not
new. What is new, to our knowledge, is:

- measuring **ballot refusal** at concurrent elections: voters who are at the
  polling station and still abstain. A web search on 15 Nov 2026 found no study
  that does this; see also Uleri (2002) on how Italian parties use abstention;
- separating passive abstainers (compliers) from deliberate ones (decliners)
  under a **binding** quorum;
- a quorum against no-quorum contrast within the same country and the same
  instrument, replicated across three quorum referendums;
- a panel with pretests and removed-treatment periods;
- bounds on the outcome at higher turnout.

Every reference must be checked against the original before it goes into the
paper. The checked list, with DOIs, is in [`paper/outline.md`](paper/outline.md),
*References*.

## Known issues and open decisions

- **Municipality identifiers.** Eligendo has no ISTAT codes. `02_build_panel.R`
  matches names to the June 2022 list and attaches ISTAT codes (7,901 of 7,903
  municipalities). Renamed municipalities are linked through the code; merged
  ones are kept apart. The main sample is 6,496 ordinary-statute municipalities,
  15 more than the preliminary panel, all of them renamings.
- **Maps.** The R package `sf` is not installed. It is needed only if we want a
  map of concurrent municipalities for the slides (`install.packages("sf")`).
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
- design: discussing alternative framings, specifications and validity threats
  (the group chose among them), and the ballot-refusal check;
- writing the scripts in `scripts/` (02 to 06, the helpers and the Stan model)
  and drafting the figures;
- the outline of the report (`paper/outline.md`), from the structure the group
  chose;
- checking references against publisher records and original documents, and
  factual claims against official sources (18 Nov; the group re-checks each one,
  see the outline);
- the raw-data manifest and `scripts/01_check_raw_data.R`;
- this README.

All numbers come from our scripts, and the group checks references and factual
claims against the original sources. The final report will include a disclosure
statement as the guidelines require. *Add each new substantive use here.*

## Changelog

Add a line, newest first, whenever something substantive changes.

- **2026-11-19** — Group meeting: writing and presentation split agreed (Team table); Nicola assembles and formats the report, Georgina proofreads; slides of the meeting added (`presentation/briefing_slides.pdf`); outline updated (who writes each section; the compliers' YES share written as a two-stage least squares estimate).
- **2026-11-18** — Stage 5, first part: `paper/outline.md` rewritten as the full plan of the report (section budgets, numbers with their source files, 27 references checked against publisher records or original documents, template set-up); the rule that a refused ballot is not counted now cites the Ministry's Circular 62/2022; the official Sicily and Friuli-Venezia Giulia counts checked; `data/raw/MANIFEST.csv` and `scripts/01_check_raw_data.R` (source and fingerprint of every raw file); Figure 3 labels no longer cross the quorum line (no number changed). Decisions: no Significance box; no slides in this step.
- **2026-11-17** — Stage 4: `06_bounds_bayes.R` (would the 2022 referendums have passed: bounds where a mayor was elected, universal concurrency with a Bayesian multilevel model checked in Stan, full turnout; Figure 3), `helpers/bayes.R`, `stan/effects_model.stan`. Checks without province effects and with April 2016 turnout; the model's referendum-turnout predictor is the 2011 and December 2016 average (April 2016 adds regression to the mean). Outline of the report (`paper/outline.md`). Paper decisions: title kept, official PNAS template, section order.
- **2026-11-16** — Stage 3: `05_robustness.R` (other specifications, sensitivity, groups, who declines, 2009 and 2025) and `05b_replication_ac.R` (replication of Armillei & Cavallotti 2021, placebo, bridge to our estimate). Presentation parts assigned; TA meeting booked for 24 Nov.
- **2026-11-16** — Stage 2: main results. Estimation tools moved to `scripts/helpers/estimation.R` and checked against the preliminary estimates; `03_descriptives.R` (balance, event study, Figure 1) and `04_main.R` (Table 1, quorum contrast, ballot refusal, Figure 2).
- **2026-11-15** — Design agreed (headline "who abstains", ballot refusal as second main result, bounds, focused Bayesian part); Stage 1: `scripts/02_build_panel.R` builds the panel with ISTAT codes, covariates, the 2009 episode and ballot-refusal counts.
- **2026-11-15** — Raw data reorganised into `referendum/`, `municipal/`, `covariates/`; 2011 and Dec 2016 referendums, all municipal elections 2012–2025, Chamber 2018 and ISTAT population 2020/2022, MEF income 2019/2021, census education 2021/2022, 2009 referendum, municipal and provincial elections, 2020 regional elections, 2020 boundaries, 2019 European elections and ISTAT altitude added; list of special-statute municipalities voting in Sep 2020 built from official sources (`scripts/00_special_statute_2020.py`); large text files stored as ZIP; `scripts/helpers/read_zip.R` added.
- **2026-11-14** — README and `.gitignore` added; repository initialised.
- **2026-11-10** — Abstract finalised (`paper/abstract.tex`).
- **2026-11-08** — Group chose the referendum IV project; preliminary analysis completed.

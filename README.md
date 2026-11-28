# The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums

*An instrumental-variable analysis with Bayesian hierarchical pooling.*

Group project for **20886 Foundations of Social Sciences – Module I** (Empirical
Research Methods and Data Analysis), MSc in Economic and Social Sciences, Bocconi
University, A.Y. 2026–2027. **Group 13, Class 21.** Option 2: a quasi-experimental
study on existing data.

> **Status (last updated 29 Nov 2026):** the **final report**
> [`paper/report/main.pdf`](paper/report/main.pdf) (5 pages, 2,940 counted words;
> the abstract does not count) and its SI Appendix
> [`paper/report/supplement.pdf`](paper/report/supplement.pdf) are proofread, and
> the **final presentation** is ready:
> [`presentation/final/slides.pdf`](presentation/final/slides.pdf) (20 slides for
> 12 minutes, one part per speaker, and a 31-slide appendix for questions) with
> the group's speaker guide
> [`presentation/final/speaker_guide.pdf`](presentation/final/speaker_guide.pdf)
> ([`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md), Step 16). Next: a timed
> rehearsal; submission on 29 Nov; presentation on 30 Nov.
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
them with people who vote anyway (*regular voters*). Second, some people come to
vote for mayor and **do not take the referendum ballot** (*decliners*), which
looks like deliberate abstention; a declined ballot does not count toward the
quorum. In June 2022 referendum voters were about 15% fewer than mayoral voters.
In the September 2020 constitutional referendum, which had no quorum, the
shortfall was 0.2%.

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

**How the report came together.** Each of us drafted their part from
[`paper/outline.md`](paper/outline.md); the drafts are in
[`collaborators/`](collaborators/), with a note on how each was used. Nicola joined
the parts into the final report ([`paper/report/`](paper/report/)), wrote the
abstract and the "Data, code and use of AI" statement, and formatted it; Georgina
proofread the whole report. The final presentation follows the same split
([`presentation/final/`](presentation/final/)).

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
| Decliners | Come to vote for mayor and do not take the referendum ballot (measured as mayoral minus referendum voters, a net shortfall) | How many seem to abstain on purpose |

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
| Estimand (23 Nov) | Every quantity describes the concurrent municipalities: each is compared with the others of its province, and the comparisons are averaged over concurrent municipalities (by electors, or equally); the observed votes of regular voters use the same weights |
| Sample | Ordinary-statute regions; special-statute regions as robustness |
| Drafting (19 Nov) | Each member drafts their part from [`paper/outline.md`](paper/outline.md) (see [Team](#team)); Nicola joins, formats and writes the abstract and AI statement; Georgina proofreads; then the final slides |
| Paper (17 Nov) | Title kept; official PNAS template; sections: Abstract, Keywords, Introduction (with institutional background and policy relevance), Literature review, Data, Methodology, Results, Discussion, Validity, Limitations, Conclusion, References |
| Paper format (18 Nov) | PNAS research-report template from Overleaf (2025), set to look like the course's PNAS-format reports of past years (orange title and headings, Helvetica, two equal columns from page 1, no logo; see the outline); no Significance box; no "Introduction" heading, as PNAS asks; slides in a later step |
| Data access (18 Nov) | `data/raw/MANIFEST.csv` lists every raw file with its official source and a SHA-256 fingerprint; `scripts/01_check_raw_data.R` confirms the files are unchanged |
| After the TA meeting (24–25 Nov) | Introduction opens with the general puzzle (falling turnout; does it change outcomes?) before Italy; a table states each identifying assumption, its checks and what remains open; OLS reported next to 2SLS; compliers depend on the election that mobilizes them (2009 provincial runoffs; mayoral against European turnout); Q1, on the Severino law, which concerns mayors, checked question by question; covariate-adjusted row; Figure 1 redrawn as two plain lines per panel (the formal event study moved to the SI); the Bayesian scenario kept as one figure with little text, as an implication of the main result. Tables made of words count toward the 3,000 words |

**How each piece is estimated.**

- **Unit.** Municipality × referendum × question. The main sample is the 6,496
  ordinary-statute municipalities present in all six referendums from 2016 to
  2026.
- **Instrument.** A mayoral election on referendum day: 753 municipalities in
  June 2022 and 606 in September 2020 (ordinary-statute regions).
- **Complier preferences.** Each municipality is compared with itself in an
  earlier referendum that had no local election (April 2016 for 2022, December
  2016 for 2020), and each concurrent municipality with the others of its
  province (province fixed effects, with the others reweighted to the electorate
  of the concurrent ones). The effect on turnout is the complier share. The
  effects on YES, NO and blank ballots per elector split the compliers, and their
  ratio is the YES share of compliers' valid ballots. The regular voters' share is
  what remains in the concurrent municipalities.
- **Ballot refusal.** Local-election voters minus referendum voters, as a share
  of local-election voters. It is a *net* shortfall (there is no record of who
  refused): it counts refusals only if nobody voted in the referendum alone and
  the two electorates are alike (EU residents may vote for mayor, Italians abroad
  vote in the referendum by post). The 2020 value of 0.2% is consistent with this
  but cannot rule out offsetting flows.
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
- **Inference.** Every standard error and interval of the main estimates comes
  from one bootstrap over municipalities (percentile intervals), which also
  captures the estimation of the reweighting; whole provinces as a check.
  Regression-based robust standard errors treat the weights as fixed and are
  smaller with elector weights; they are kept in the output as `*_se_reg`.
  The five 2022 questions pooled are the primary summary, chosen when we planned
  the preliminary analysis (not preregistered); every question is reported.
- **Identification checks.** Balance; pretests (2011, December 2016, 2020, relative
  to April 2016); removed treatment (2025, 2026); an instrument based on the
  predicted cycle (voted in June 2017); single-candidate mayoral races (a weaker
  local contest, not none); the no-quorum contrast (suggestive: 2020 differs from
  2022 in more than the quorum).

**The four validity types**, as they will appear in the paper:

| Type | Main threats | Our answer |
|---|---|---|
| Statistical conclusion | Spatial correlation; five related questions; ratios of estimates; detectable pre-existing differences | Bootstrap over municipalities and over provinces; one primary summary, all questions reported; conditional sensitivity analysis |
| Internal | Electoral cycle not random; mayoral campaigns may sway regular voters; runoff towns are selected | First differences; pretests; removed treatment; predicted-cycle instrument; single-candidate races; no-quorum contrast |
| Construct | Compliers are passive abstainers only; refusal is a net shortfall between two electorates; blank ballots are not only indifference; "deliberate" is not provably "strategic" | Stated explicitly; negative shortfalls reported; bounds conditional on the reading of the shortfall |
| External | Concurrent municipalities are larger and more southern; compliers of a mayoral election may differ from those of other elections; one country; the national scenario assumes unchanged behaviour | Estimates describe their electors; 2009 provincial runoffs and mayoral against European turnout; shortfall replicated in 2009 and 2025; checks on large cities and on the election day of the predictor |

**The final report** ([`paper/report/main.pdf`](paper/report/main.pdf), 2,940
counted words including Table 2; the abstract does not count): four figures (the comparison at a glance; the
shortfall and the four groups of electors; compliers against regular voters in
every referendum; the model-based scenario) and two tables (main estimates with
OLS; identifying assumptions). Everything else is in the SI Appendix. The plan it
was written from is [`paper/outline.md`](paper/outline.md).

## Results so far

From `scripts/03_descriptives.R` to `07_figures.R`, on the main sample of 6,496
municipalities, as revised on 23 Nov 2026 after an independent review and
extended on 25 Nov after the TA meeting (see
[`docs/PROJECT_LOG.md`](docs/PROJECT_LOG.md), Steps 10 to 12).
Every estimate now describes the electors (or, unweighted, the municipalities)
of the concurrent municipalities: each one is compared with the other
municipalities of its province, and the comparisons are averaged over the
concurrent municipalities.

**1. A mayoral election on referendum day raises turnout sharply (H1).**
In the six referendums without mayoral elections, concurrent municipalities and
the other municipalities of the same provinces voted alike; on 12 June 2022
turnout was 51% against 15%, and the YES share 61% against 70% (Figure 1).
Within province, the differences before 2022 are at most 0.3 points in turnout
and 1.2 in the YES share (elector-weighted; 0.5 unweighted); after 2022 up to 1.4
and 2.5. The joint tests reject equality for the YES share (most clearly
elector-weighted, p = 0.001), not for turnout. The formal event study is in the
SI Appendix (`figS_event_study_2022`).

![Figure 1: the comparison at a glance](output/figures/fig1_comparison.png)

**2. Under a quorum, compliers' valid ballots are less favourable to YES than
regular voters'; without a quorum there is no robust difference (H3).** Bootstrap
standard errors in brackets.

| | June 2022 (quorum), weighted | June 2022, unweighted | Sept 2020 (no quorum), weighted | Sept 2020, unweighted |
|---|---|---|---|---|
| Concurrent municipalities | 744 | 744 | 604 | 604 |
| Effect on turnout = share of compliers (points) | 35.9 (1.4) | 39.1 (0.5) | 19.1 (1.1) | 24.5 (0.5) |
| YES share of compliers' valid ballots | 56.4% (1.2) | 60.8% (0.5) | 77.6% (2.9) | 72.9% (1.1) |
| YES share of regular voters' valid ballots | 70.4% (0.8) | 71.5% (0.5) | 70.5% (0.7) | 72.7% (0.4) |
| Gap (points) | −14.0 (1.8) | −10.7 (0.9) | +7.0 (3.4) | +0.3 (1.4) |
| 95% interval of the gap | −17.8 to −10.9 | −12.6 to −9.0 | −1.5 to +11.8 | −2.4 to +3.0 |
| YES share of all compliers' ballots (blank and invalid included) | 44.7% | 45.7% | 72.0% | 66.1% |
| Compliers casting a blank or invalid ballot | 21% | 25% | 7% | 9% |

"Weighted" counts every elector of the concurrent municipalities the same and is
our headline; "unweighted" counts every concurrent municipality the same. The
2022 gap minus the 2020 gap is −21.1 points weighted (s.e. 3.9) and −11.0
unweighted (s.e. 1.6). The two years differ in more than the quorum, so this
contrast is suggestive, not a causal effect of the quorum.

**OLS against 2SLS** (`ols_vs_iv.csv`). The same regression without the
instrument gives 60.1% YES per extra valid vote weighted (65.2% unweighted),
above the 2SLS 56.4% (60.8%). Among municipalities without a mayoral election,
where turnout changes for other reasons, changes in YES and valid votes were
about one-for-one (slope 1.03 weighted, 0.97 unweighted): consistent with
supporter mobilization, which would make OLS mix who votes with how they vote,
although a regression slope does not identify its cause. In 2020 OLS and 2SLS are close (77.0 against 77.6 weighted).

![Figure 3: compliers against regular voters](output/figures/fig3_compliers_regular.png)

**3. Under a quorum, referendum voters fall about one in seven short of
local-election voters; without a quorum almost not at all (H2).** These come from
two official totals per municipality; there is no record of who refused a
ballot, so the difference is a *net* shortfall (people who voted only for mayor
minus people who voted only in the referendum). It is negative in 3 of 753
municipalities in 2022 and in 149 of 606 in 2020.

| Referendum | Local election the same day | Municipalities | Local voters | Shortfall |
|---|---|---|---|---|
| June 2009, quorum | Municipal or provincial runoff | 1,675 | 6.73 million | 16.3% |
| June 2022, quorum | Municipal first round | 753 | 3.74 million | 14.9% |
| June 2025, quorum | Municipal runoff | 13 | 0.24 million | 14.6% |
| September 2020, no quorum | Municipal first round | 606 | 3.10 million | 0.2% |

![Figure 2: ballot refusal and the four groups of electors](output/figures/fig2_ballot_refusal.png)

In June 2022, of every 100 electors where a mayor was being elected, 15 were
regular voters, 36 compliers, 9 decliners and 40 did not come. Compliers are
about 42% of those who would otherwise have stayed home; the rest are not
observed.

**4. The 2022 gap in other specifications and under pre-existing differences
(Stage 3).**

| Check | Gap, weighted | Gap, unweighted |
|---|---|---|
| Main estimate | −14.0 (1.8) | −10.7 (0.9) |
| Twelve other specifications: range | −10.2 to −15.4 | −9.1 to −11.9 (−19.1 without fixed effects) |
| Pre-treatment covariates (size, density, altitude, income, education, age, 2018 party votes) | −10.8 (1.2) | −10.2 (0.7) |
| Questions 2 to 5 only (without Q1, the Severino law, which concerns mayors) | −15.1 (1.6) | −11.9 (0.9) |
| Subtracting the differences of each earlier referendum (2011, Dec 2016, 2020) | −10.4 to −20.5 | −8.7 to −14.1 |
| Subtracting the differences of March 2026 (joint bootstrap 95% interval) | −1.7 [−10.5, 9.3] | −8.3 [−11.4, −5.4] |
| Worst combination of differences | −0.8 | −6.3 |
| Seventeen groups of municipalities: range | −4.2 to −20.2 | −6.2 to −12.7 |
| Towns with a single mayoral candidate | −6.0 (2.6) | −6.3 (2.3) |

The other specifications change the baseline referendum, the fixed effects, the
sample (regular calendar only, no mergers, small towns, Sardinia added), the
instrument (the electoral calendar alone), add covariates, or leave out Q1; the
comparison without fixed effects is not credible. Q1 is the question about mayors:
its complier share and its shortfall (14.8%) are the same as the other questions',
and leaving it out widens the gap. The sensitivity rows
are conditional: they show what differences of the size seen in other
referendums would do, not that larger ones are impossible. **The elector-weighted
gap is the less robust of the two**: the differences seen in March 2026 nearly
remove it, while the unweighted gap stays clearly negative.

**5. The same gap appears in the other two quorum referendums.**

| Referendum, local election | Concurrent municipalities | Gap, weighted | Gap, unweighted |
|---|---|---|---|
| June 2025, mayoral runoffs | 13 | −20.9 (3.3) | −19.0 (5.6) |
| June 2009, mayoral runoffs | 66 | −7.7 (1.3) | −12.3 (1.0) |
| June 2009, provincial runoffs | 1,516 | −12.1 (4.0) | −11.4 (3.8) |

A runoff happens only where no candidate won an absolute majority in the first
round, so these municipalities are selected and the comparisons are weaker than
2022. They are supporting evidence.

**5b. Different elections, different compliers.** In 2009, provincial runoffs, a
different election, also brought out compliers less favourable to YES (−12.1).
In the 2022 concurrent municipalities, mayoral turnout exceeded turnout in the
2019 European election by 20 points in the South and fell 9 points short in the
North (`mayoral_vs_european_turnout.csv`). The gap is smaller where mayoral
turnout exceeds European turnout more (+0.5, s.e. 4.6, in the top third; −20.9,
s.e. 2.5, in the bottom third). Exploratory and municipal: it uses 2022 turnout
itself and two different electoral rolls (the mayoral roll includes Italians
abroad: on the referendum roll mayoral turnout is 60.0%, on its own 54.7%),
follows the North–South split, and says nothing about individual voting
histories.

**6. In 2020, without a quorum, there is no robust gap.** Across the
specifications with fixed effects and the two weightings the 2020 gap ranges
from −3.3 to +11.8 points, and changes sign with the baseline referendum and the
weighting.

**7. The closest paper is replicated and reconciled.** Armillei & Cavallotti
(2021) compare municipalities within the single year 2020, with controls.

| | Their Table 2 | Their regression on our data |
|---|---|---|
| Turnout (points) | +24.25 (0.53) | +24.48 (0.52) |
| YES share (points) | −0.96 (0.22) | −0.77 (0.23) |
| Blank ballots (points) | +1.99 (0.08) | +2.05 (0.09) |

- Their YES-share effect implies a complier gap of −1.2 points (s.e. 0.9), not
  far from zero.
- **Placebo:** applied to December 2016, four years before the 2020 elections,
  their regression gives a turnout difference of +1.0 point (s.e. 0.2) and −0.4
  on the YES share (0.3): part of their cross-sectional comparison reflects
  differences that predate 2020. This does not make their whole result spurious.
- Once each municipality is compared with itself, the YES-share effect falls to
  −0.3 (0.3) and the gap to +0.4 (1.4), close to our estimate.
- We count 952 municipalities voting for mayor on 20–21 September 2020; they
  report 962 and the Tuttitalia tally gives 955. The differences are one
  municipality each in Abruzzo, Friuli-Venezia Giulia and Tuscany, plus seven we
  cannot trace.
- Their second design, a comparison across regional borders for *regional*
  elections, is a different treatment from ours. We decided not to replicate it
  and say so in the paper.

**8. The shortfall is not explained by emigrants coming home to vote.** Italians
living abroad are on the municipal roll but vote in the referendum by post. Where
they are fewest (3% of the roll), the 2022 shortfall was still 11.6% of local
voters; in 2020 it was 0.1% there and 1.4% where they are most numerous. It is
smaller where the centre-right, which sponsored the 2022 questions, is stronger
(−4.5 points per standard deviation), and larger in smaller, poorer and older
municipalities.

**9. Would the 2022 referendums have passed with more voters? (H4, Stage 4).**
Three steps, from the fewest assumptions to the most. Turnout counts every
elector, abroad included; YES shares are of valid votes.

| | Turnout | Q1 | Q2 | Q3 | Q4 | Q5 |
|---|---|---|---|---|---|---|
| Actual vote, all of Italy and abroad | 20.5% | 53.1% | 55.4% | 73.3% | 71.3% | 71.6% |
| **Where a mayor was elected** (744 municipalities, official totals) | 51.2% | 51.0% | 52.6% | 68.9% | 66.3% | 67.0% |
| … counting the decliners, all as NO | 60.0% | 42.5% | 43.6% | 57.1% | 54.8% | 55.4% |
| **A mayoral election everywhere**, decliners stay away (model, medians) | 49.3% | 51.5% | 53.1% | 68.7% | 66.1% | 66.7% |
| … decliners take the ballot, all vote NO | 57.7% | 42.9% | 44.2% | 57.1% | 54.8% | 55.4% |

![Figure 4: would the referendums have passed (model-based scenario)](output/figures/fig4_outcome.png)

- **Where a mayor was elected** no model is needed, but the bounds read the
  shortfall as refusals: turnout there was 51.2%, and YES won all five questions.
  Counting every decliner as NO, Q1 and Q2 would lose and Q3 to Q5 would still win.
- **A mayoral election everywhere** ("universal concurrency", a model-based
  scenario): median turnout 49.3% (Q1; 95% credible interval 48.5 to 50.0). The
  posterior probability of reaching the quorum is 0.02 to 0.04 depending on the
  question; YES wins all five among valid votes in more than 99% of draws. Had
  the decliners taken the ballot, median turnout would have been 57.7%, and Q3 to
  Q5 would have passed even if every decliner voted NO.
- **Full turnout:** YES would lose Q3 to Q5 only if those who stayed home were
  less than 43.1% to 43.7% YES, far below the compliers' 60.5% to 63.5%. Q1 and Q2 are toss-ups.
  This describes an assumption, not an estimate of how never-voters would vote.
- **Checks** (median Q1 turnout): election-day adjustment of the mayoral-turnout predictor, 48.8%; cities over 30,000 electors capped by their own mayoral turnout, 48.5%; a simple version without the model (average effects by area and size), 49.0%; special-statute regions left as they were, 45.6%; the same model without province effects, 49.4%; April 2016 turnout as predictor, 49.4%, or 49.7% without province effects (probability of the quorum 0.16 to 0.20). A tighter or looser prior changes
  nothing; the same model fitted in Stan gives the same answers.
- **Why the election-day check.** Most concurrent municipalities last elected
  their mayor on 11 June 2017, a day with no other vote; most of the others did so
  on 26 May 2019 (with the European elections) or 20 September 2020 (with the
  constitutional referendum). For comparable municipalities, mayoral turnout was
  6.9 points higher on the first day and 5.3 on the second than in June
  2017, so the main model may overstate what a mayoral election would add there.
  Removing these day effects gives 48.8%.
- **Why referendum turnout is measured in 2011 and December 2016.** April 2016
  is the starting point of the effects, so a municipality with an unusually high
  turnout that day shows a smaller change for that reason alone (regression to
  the mean). Its slope roughly doubles when municipalities are compared within
  their province; the slope of the 2011 and December 2016 average hardly moves.
- **What it means.** In the scenario, the deliberate abstainers would have been
  pivotal: by refusing the ballot they would have kept turnout below the quorum,
  and three questions would have failed that would have passed had they voted
  against them. This is the "no-show paradox" of turnout quorums that theory
  predicts. In the actual vote, with 20.5% turnout, the quorum was out of reach
  whatever the decliners did.

**What to keep in mind.**

- **The comparison is good but not perfect** (see 1 and 4). The elector-weighted
  results lean on large municipalities and are more sensitive to pre-existing
  differences than the unweighted ones.
- **2020 is the weaker leg.** The honest statement is "no robust gap in 2020",
  not "exactly zero".
- **One oddity in the data:** in Castelguidone a single person voted in the 2022
  mayoral election (one outside list, boycotted). It stays in the estimates as a
  municipality with a scheduled election and is left out of the
  municipality-level analysis of the shortfall.
- **On Q1 and Q2 compliers' valid ballots were just under half YES** (47.9% and
  49.0%, weighted), before counting the decliners.
- **Shortfall figures average over a referendum's questions.**
- A rainfall instrument was tested in the preliminary analysis and dropped: its
  effect on turnout is too weak.
- **Universal concurrency is a scenario, not an observation.** It assumes that
  municipalities without a mayoral election would have reacted like similar ones
  that had one, with campaigns and boycott calls unchanged. Its probabilities are
  conditional on the model. The decliners' vote is never observed: hence bounds.
- **Sicily and Friuli-Venezia Giulia** run their own municipal elections, which
  are not in the Ministry's files. Since 23 Nov the municipalities that voted for
  mayor on 12 June 2022 come from the official regional lists (120 in Sicily, 33
  in Friuli-Venezia Giulia; `scripts/00b_special_statute_2022.py`). The earlier
  turnout-jump rule missed one Sicilian municipality and flagged one in Valle
  d'Aosta, which voted on 15 May; the forecast does not change.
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
| `municipal/special_statute_20220612/` | Official sources for the special-statute municipalities that voted on 12 June 2022, which Eligendo does not cover (added 23 Nov 2026): Regione Siciliana press releases of 1 April and 10 June 2022 (the 120 municipalities), the Friuli-Venezia Giulia list of the 33 municipalities called to vote, and the Valle d'Aosta decree calling its 2022 elections for 15 May. `scripts/00b_special_statute_2022.py` turns them into `data/processed/special_statute_comunali_20220612.csv` |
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
│   └── report/               the final report and SI Appendix (PDF and LaTeX sources)
├── collaborators/            the group's section drafts of 24 Nov, and how each was used
├── presentation/             final/: the final slides, speaker guide and their scripts; 2026-11-19_briefing/briefing_slides.pdf: slides of the 19 Nov meeting
└── preliminary analysis/     frozen proposal-stage package (see its own README)
```

`preliminary analysis/` is a reference snapshot. Do not develop in it; port and
improve its code in `scripts/`.

**Scripts** (update as they are written):

| Script | Stage | Purpose | Status |
|---|---|---|---|
| `00_special_statute_2020.py` | – | Lists the special-statute municipalities that voted on 20–21 Sep 2020, from official sources (Python; needs `pdftotext`) | done |
| `00b_special_statute_2022.py` | – | Lists the special-statute municipalities that voted on 12 June 2022 (Sicily 120, Friuli-Venezia Giulia 33), from official regional sources (Python; needs `pdftotext`) | done (23 Nov) |
| `01_check_raw_data.R` | 5 | Checks every raw file against its fingerprint in `data/raw/MANIFEST.csv` (the data-access instructions); `--write` updates the manifest after adding a file | done |
| `02_build_panel.R` | 1 | Reads every raw file, harmonises municipality ids, attaches ISTAT codes and covariates, builds the panel | done |
| `helpers/estimation.R` | 2 | The estimation tools shared by scripts 03 to 06, explained in plain words | done |
| `helpers/plot_style.R` | 2 | One look for every figure | done |
| `checks/check_against_preliminary.R` | 2 | Confirms the new code returns the preliminary estimates on the same municipalities | done |
| `03_descriptives.R` | 2 | Referendums at a glance, balance and who the concurrent municipalities are, event study, Figure 1 | done (Figure 1 redrawn 25 Nov) |
| `04_main.R` | 2 | Complier estimates (Table 1), OLS against 2SLS, quorum contrast, ballot refusal (also by question) and the four groups (Figure 2) | done (OLS added 25 Nov) |
| `05_robustness.R` | 3 | Other specifications (with covariates; without Q1), sensitivity to pre-existing differences (with a bootstrap interval for March 2026), groups of municipalities (with mayoral against European turnout), who declines, 2009 and 2025 | done (rows added 25 Nov) |
| `05b_replication_ac.R` | 3 | Armillei & Cavallotti (2021): replication, placebo, bridge to our estimate | done |
| `06_bounds_bayes.R` | 4 | Would the referendums have passed: bounds where a mayor was elected, universal concurrency (Bayesian model), full turnout | done |
| `07_figures.R` | 5 | Figures 3 (compliers against regular voters in every referendum) and 4 (the scenario), drawn from the tables of 04 to 06 without rerunning them | done (25 Nov) |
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
| `special_statute_comunali_20220612.csv` | Built by `00b_special_statute_2022.py` |

`output/tables/data_verification.csv` logs row counts, match rates and checks from
the last build. Read `istat` as text so leading zeros survive.

**Results** in `output/` (rebuild with scripts 03 to 06):

| File | Content |
|---|---|
| `tables/main_estimates.csv` | Table 1: compliers and regular voters, by question and weighting |
| `tables/ols_vs_iv.csv` | The same regression without the instrument (three OLS versions) against 2SLS |
| `tables/shortfall_by_question_2022.csv` | The 2022 shortfall question by question |
| `tables/fig1_lines.csv` | The numbers drawn in Figure 1 |
| `tables/mayoral_vs_european_turnout.csv` | Mayoral (2022) against European (2019) turnout in the concurrent municipalities, by area |
| `tables/sensitivity_march2026_interval.csv` | The gap net of the March 2026 differences, with a joint bootstrap interval |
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
| `tables/bayes_last_mayoral_dates.csv` | The election day behind each municipality's mayoral-turnout predictor (the 744 model municipalities, the other concurrent ones, those predicted), and the day effects |
| `tables/heterogeneity_2022.csv` | The gap in seventeen groups of municipalities, and in thirds of mayoral against European turnout |
| `tables/other_quorum_referendums.csv` | Complier estimates for 2009 and 2025 |
| `tables/who_declines_2022.csv`, `ballot_refusal_by_electors_abroad.csv` | Where ballot refusal is higher; the electors-abroad check |
| `tables/replication_ac_*.csv` | Replication of Armillei & Cavallotti (2021): their table, placebo, bridge |
| `tables/h4_bounds_concurrent.csv` | Where a mayor was elected: turnout and YES shares with the decliners counted as all NO and as all YES |
| `tables/h4_universal_concurrency.csv` | A mayoral election everywhere: national turnout, YES shares and probabilities, main model and seven checks |
| `tables/h4_full_turnout.csv` | Full turnout: the breakdown value against the compliers' YES share |
| `tables/h4_special_statute.csv` | Official special-statute concurrency on 12 June 2022 (regional lists) against the old turnout-jump rule |
| `tables/bayes_*.csv` | The Bayesian model: coefficients (main model, and the versions without province effects, with April 2016 turnout and with the election-day adjustment), convergence and constraints, the Stan check, the prior check, the election day behind each predictor |
| `figures/fig1_comparison`, `fig2_ballot_refusal`, `fig3_compliers_regular`, `fig4_outcome` | The paper's four figures, wide (PDF and PNG; for slides and this README) |
| `figures/fig*_col` | The same four figures one column wide, as set in the report (drawn by `07_figures.R`) |
| `figures/figS_*` | Supplementary figures: who the concurrent municipalities are, 2022 and 2020 event studies, raw averages, compliers by question, robustness, groups |

## How to reproduce

**Requirements**

- R ≥ 4.3 with these packages: `data.table`, `fixest`, `readxl`, `ggplot2`,
  `patchwork`, `stringi`, `jsonlite`, `curl`, `foreign`, `posterior`, `digest`.
  `cmdstanr` (with CmdStan) is optional and only used for the Stan check in
  `06_bounds_bayes.R`; without it the script skips that check.
- Python 3, standard library only, plus `pdftotext` (poppler; `brew install poppler` on macOS), for `00_special_statute_2020.py` and `00b_special_statute_2022.py`.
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

Run the scripts in numeric order from `scripts/` (`05_robustness.R` reads the main
rows from `04_main.R`'s output, so run 04 first). Random seeds are fixed
(`20261104`); a rebuild from a fresh copy of the repository reproduces every output
file.

```sh
cd scripts
python3 -I 00_special_statute_2020.py   # optional: its output is already committed
python3 -I 00b_special_statute_2022.py  # optional: its output is already committed
Rscript 01_check_raw_data.R             # a few seconds; every raw file unchanged?
Rscript 02_build_panel.R                # about one minute; writes data/processed/
Rscript 03_descriptives.R               # a few seconds; balance, event study, Figure 1
Rscript 04_main.R                       # about two minutes; Table 1, OLS, Figure 2
Rscript 05_robustness.R                 # about five minutes; robustness, groups, 2009 and 2025
Rscript 05b_replication_ac.R            # about two minutes; replication of the closest paper
Rscript 06_bounds_bayes.R               # 15 to 30 minutes; would the referendums have passed
Rscript 07_figures.R                    # seconds; Figures 3 and 4
Rscript checks/check_against_preliminary.R   # optional check
```

**Paper**

```sh
cd paper && latexmk -pdf abstract.tex && latexmk -c
cd report && Rscript make_tables.R && latexmk supplement.tex && latexmk main.tex && ./wordcount.sh
```

The report needs the PNAS class from Overleaf in `paper/pnas-template/` (not in the
repository; see [`paper/report/README.md`](paper/report/README.md)).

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
| 24 Nov 2026, 10:00 | TA appointment (one per group): held; comments merged into the report on 25 Nov |
| 29 Nov 2026 | Final report (PNAS style, ≤ 3,000 words), slides and code on Blackboard |
| 30 Nov – 3 Dec 2026 | Presentation (max 12 minutes; every member speaks) |

**Stages.** Each stage is a branch and a pull request, reviewed before merging.

| Stage | Content | Target dates | Status |
|---|---|---|---|
| 1 | Municipality panel | 16–17 Nov | done (15 Nov) |
| 2 | Main estimates and ballot refusal; TA meeting with these | 18–20 Nov | done (16 Nov); TA meeting to book |
| 3 | Robustness, sensitivity to the small pre-existing differences, heterogeneity, Armillei & Cavallotti replication, 2009 and 2025 | 17–22 Nov | done (16 Nov) |
| 4 | Bounds, counterfactuals, Bayesian model; outline of the paper | 23–24 Nov | done (17 Nov) |
| 5 | Paper, supplement, slides, access instructions | 18–28 Nov | report and SI published (25 Nov); proofread (27–28 Nov); final slides (28 Nov) |

**To do**

- [x] Choose the project and write the abstract
- [x] Preliminary analysis and feasibility check
- [x] Download the raw data
- [x] Agree the design: headline, hypotheses, main model, validity plan (15 Nov)
- [x] Stage 1: build the panel with ISTAT codes, covariates and ballot-refusal counts
- [x] Assign presentation parts in the [Team](#team) table (15 Nov; new split for report and presentation agreed on 19 Nov)
- [x] Book the TA meeting: 24 Nov, 10:00
- [x] TA meeting (24 Nov): comments merged into the report (25 Nov). Word count: text counts, and so does a table made of words; captions, numeric tables, references and the SI do not
- [x] Stage 2: main estimates, event study, ballot refusal
- [x] Stage 3: robustness; sensitivity to pre-existing differences; groups; 2009 and 2025; replication of Armillei & Cavallotti (2021)
- [x] Decided (16 Nov): their border design for regional elections is not replicated. It is a different treatment from ours; the paper will say so
- [x] Stage 4: bounds and Bayesian model
- [x] Outline of the report for the group: [`paper/outline.md`](paper/outline.md) (17 Nov)
- [x] Choose the template: the official PNAS research-report template from Overleaf ("Template for preparing your research report submission to PNAS using Overleaf (2025)"); how to set it up is in [`paper/outline.md`](paper/outline.md), *Format and length*
- [x] Check every reference against the original and every factual claim against an official or reliable source (18 Nov; list in [`paper/outline.md`](paper/outline.md))
- [x] Cite the Ministry's own instructions for the rule that a declined ballot does not count toward the quorum: Circular 62/2022, section G
- [x] Check the official number of municipalities that voted for mayor on 12 June 2022 in Sicily (120) and Friuli-Venezia Giulia (33); since 23 Nov their identities come from the official regional lists
- [x] Revisions after the independent review (23 Nov): estimand aligned to the concurrent municipalities, official special-statute lists, election-day check of the predictor, net-shortfall wording, Q3 label, one bootstrap source for the main rows
- [x] Data-access instructions: `data/raw/MANIFEST.csv` and `scripts/01_check_raw_data.R`
- [x] Stage 5: report and SI (all four validity types, AI disclosure, verified references), published 25 Nov
- [x] Proofreading (Georgina, 27–28 Nov)
- [x] Final slides and speaker guide (28 Nov): [`presentation/final/`](presentation/final/)
- [ ] Timed rehearsal (12 minutes, every member speaks)
- [ ] Submit report, slides and code on Blackboard (29 Nov)

## Related literature and contribution

**What is known.**

- **Concurrent elections raise turnout.** Cantoni, Gazzè & Schafer (2021, *EJPE*)
  and Armillei & Cavallotti (2021, BAFFI CAREFIN Working Paper No. 164) show this for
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
- **Maps.** The maps of the final slides need the R package `sf`
  (`install.packages("sf")`); nothing else uses it.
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
- the revisions of 23 Nov: checking an independent review of the draft against
  the code, changing the estimation and rerunning the analysis (Claude Code);
- the slides and study guide for the TA meeting (24 Nov), and explanations of the
  design for the group (Claude Code, including Claude Sonnet 5.5);
- the final version (25 Nov): merging the group's drafts, adding the checks the TA
  asked for, redrawing the figures and checking new references (Claude Code);
- the final presentation (28 Nov): drafting the slides, their figures and the
  speaker guide, checking the European Parliament turnout series, and checking
  the proofreading edits and the word count (Claude Code; Claude Opus 5.5 and
  Sonnet 5.5);
- this README.

An independent review of the draft report and supplement was produced with
ChatGPT (OpenAI; 6.1-Sol, Ultra); every point was checked against the code before
we changed anything.

All numbers come from our scripts, and the group checks references and factual
claims against the original sources. The final report includes a disclosure
statement, as the guidelines require. *Add each new substantive use here.*

## Changelog

Add a line, newest first, whenever something substantive changes.

- **2026-11-29** — Report, last additions within the words freed by the abstract: the Bayesian model explained (inputs, partial pooling, the assumption behind the predictions, how uncertainty reaches the national scenario); validity made more explicit (first-stage strength; the exclusion and parallel-changes threats, each with the direction of its bias); a policy implication for referendum design (participation against approval quorums); "Q1 also concerned mayors". To keep 5 pages with every figure next to its text, the Inference subsection was folded into statistical conclusion validity and a few details already in the SI were cut. 5 pages, 2,940 words. No estimate changed. See `docs/PROJECT_LOG.md`, Step 16.

- **2026-11-28** — Final presentation (`presentation/final/`): 20 slides for 12 minutes in the Team table's order, a 31-slide appendix linked by buttons, and a speaker guide with scripts, tough questions and the numbers to know; slide figures redrawn from `output/` with no number re-estimated. Report: a second round of Georgina's proofreading; "YES won each question" clarifies the 53.1–73.3% range. The abstract no longer counts toward the 3,000 words (instructors, 28 Nov): `wordcount.sh` leaves it out and prints the count by section. 5 pages, 2,811 words. No estimate changed. See `docs/PROJECT_LOG.md`, Step 16.

- **2026-11-27** — Proofreading by Georgina Smiles: punctuation, clearer references and shorter phrasings adopted; edits that would change meaning, defined terms or add words left out. 5 pages, 2,989 words. No estimate changed. See `docs/PROJECT_LOG.md`, Step 15.
- **2026-11-26** — The group's comments on the report: "percentage points" at first use; OLS introduced as a descriptive benchmark, not a causal estimate; monotonicity discussed under internal validity; the reason for studying Italy stated in the abstract and before the findings in the introduction; two redundant sentences and a clause cut. 5 pages, 2,998 words. No estimate changed. See `docs/PROJECT_LOG.md`, Step 14.
- **2026-11-25 (evening)** — Final corrections after a last review of the PDFs: the national scenario described by posterior medians (some credible intervals cross 50%); the Fig. 3 caption no longer implies intervals it does not show; the mayoral–European split kept exploratory and municipal, with its electoral rolls reconciled (54.7% on the mayoral roll, 60.0% on the referendum roll); the OLS slope described as an association; compliers' YES share qualified as pooled valid ballots; an unsupported inference about Q1 removed in the SI; other-year concurrency described exactly. Layout: figures and Table 2 one column wide next to their text, Table 1 full width; 5 pages, 2,983 words. No estimate changed. See `docs/PROJECT_LOG.md`, Step 13.
- **2026-11-25** — Final report and SI Appendix published (`paper/report/`), merging the group's drafts (`collaborators/`) and the TA's comments of 24 Nov. New analyses, all added without changing any earlier number: OLS against 2SLS (`ols_vs_iv.csv`), pre-treatment covariates and the outcome without Q1 as robustness rows, a joint bootstrap interval for the gap net of the March 2026 differences (weighted −1.7 [−10.5, 9.3]), mayoral against European turnout and the gap by its thirds, the shortfall by question. Figure 1 redrawn as plain lines (event study to the SI); new Figure 3 (compliers against regular voters everywhere); the scenario is Figure 4, drawn by the new `07_figures.R`. `helpers/estimation.R` can hold covariates fixed. See `docs/PROJECT_LOG.md`, Step 12.
- **2026-11-23** — Second review, internal inconsistencies only: every standard error of the main estimates from one bootstrap (the regression ones understated the elector-weighted uncertainty; gaps and intervals unchanged); the predictor-date table separates the 744 model municipalities from the other concurrent ones; overlapping 2009 rows relabelled; probabilities never printed as 0 or 1; net-shortfall wording in the outline. See `docs/PROJECT_LOG.md`, Step 11.
- **2026-11-23** — Revisions after an independent review. Estimates now describe the electors of the concurrent municipalities (comparisons reweighted within province; regular voters' votes with the same weights): 2022 gap −14.0 (1.8) weighted, −10.7 (0.9) unweighted; 2020 +7.0 and +0.3. Event study, balance and sensitivity use the same weights; the weighted gap is now the less robust one to pre-existing differences. Concurrency in Sicily and Friuli-Venezia Giulia from official regional lists (`00b_special_statute_2022.py`, new raw files and manifest rows). New check of the mayoral-turnout predictor for its election day. Ballot refusal described as a net shortfall, with negative cases reported. Robustness main rows read from `04_main.R`. Q3 relabelled "separation of functions" (panel rebuilt, only that label changed). Armillei & Cavallotti cited as Working Paper No. 164. Outline updated.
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

# Paper outline

**The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums**

Nicola Aldieri, Tommaso Maria Bertolusso, Pietro De Giosa, Francesco Litterio, Georgina Margaret Smiles.
Bocconi University, Foundations of Social Sciences, Module I, Group 13 (Class 21), 2026–2027.

This is the plan of the final report: what each section says, how long it is, which numbers it
uses and where they come from. It is written so that everyone can draft a section from it.

**How to use it**

1. Read [The argument on one page](#the-argument-on-one-page) first. Every section serves it.
2. Use only the numbers listed here. Each comes with the file in `output/tables/` that produces
   it, so it can be checked. If you need a number that is not here, ask Nicola.
3. Use the words in the [glossary](#glossary) exactly as written, everywhere.
4. Open and check every reference before it goes in (see [References](#references)).
5. Mark anything you are unsure about with **[check]** rather than guessing.

**Deadlines.** Report, slides and code on Blackboard by **29 November 2026**. Presentation
30 November to 3 December, 12 minutes, everyone speaks and answers questions. TA meeting on
**24 November, 10:00**: bring the questions at the end of this file.

---

## Contents

- [The argument on one page](#the-argument-on-one-page)
- [Glossary](#glossary)
- [Format and length](#format-and-length)
- [Section by section](#section-by-section)
- [Figures and table](#figures-and-table)
- [Supplementary material](#supplementary-material-si-appendix)
- [References](#references)
- [Before we submit](#before-we-submit)

---

## The argument on one page

**The question.** Italian abrogative referendums are valid only if more than half of all
electors vote. Opponents can therefore defeat a proposal simply by staying home. So who are the
people who stay home: those who do not care (the indifferent), or those who are against (the
opposed)? Are they a "silent majority" against the proposals?

**Why it is hard to answer.** Abstainers do not vote, so we never see their preferences.

**Our idea.** On 12 June 2022 Italy voted on five referendums on the justice system. Turnout was
20.5%, far below the 50% quorum, although YES won 53% to 73% of valid votes. That same day, 744
municipalities of our main sample also elected their mayor. The mayoral election brought people
to the polling station at no extra cost, and once there each of them could take the referendum
ballot or refuse it. Comparing these municipalities with the others of the same province, before
and after, separates three groups among the people who came:

- **regular voters**, who vote in the referendum anyway;
- **compliers**, who voted in the referendum only because they were there for the mayor
  (passive abstainers, normally);
- **decliners**, who voted for mayor but refused the referendum ballot (deliberate abstainers).
  A refused ballot does not count toward the quorum.

**What we find.**

1. The mayoral election raised referendum turnout by **37 points**.
2. Compliers were **11 points less favourable to YES** than regular voters (57.5% against
   68.8%), and a quarter of them cast a blank or invalid ballot.
3. **15%** of mayoral voters refused the referendum ballot. In 2020, in a referendum without a
   quorum, only **0.2%** did. Deliberate abstention exists, and it appears only when a quorum
   makes abstaining count.
4. Without a quorum (2020) there is **no robust difference** between compliers and regular voters.
5. Had every municipality elected its mayor that day, turnout would have stopped at about
   **49%**, just short of the quorum. Had the decliners taken the ballot, it would have been about
   **58%**: three of the five questions would then have passed even if every decliner had voted NO.

**The answer to the title.** The people who stay home are not a silent majority against the
proposals. Most abstainers are passive and lukewarm. A minority abstains deliberately, and under
a turnout quorum that minority can decide the outcome: the "no-show paradox" that theory predicts.

---

## Glossary

| Term | Meaning (use exactly these words) |
|---|---|
| Quorum | The rule that an abrogative referendum is valid only if more than 50% of all electors vote, including electors abroad |
| Concurrent municipality | A municipality that elected its mayor on the referendum day |
| Regular voters | People who vote in the referendum anyway |
| Compliers | People who voted in the referendum only because the mayoral election brought them to the polling station |
| Decliners | People who voted for mayor but refused the referendum ballot |
| Ballot refusal (rate) | Decliners as a share of mayoral voters |
| Complier share, π | The extra referendum turnout caused by the mayoral election, as a share of electors |
| θC, θA | The YES share of valid votes among compliers (θC) and among regular voters (θA) |
| Gap | θC − θA. Negative: compliers are less favourable to YES |
| Universal concurrency | The scenario in which every Italian municipality elects its mayor on referendum day |
| Elector-weighted | Every elector counts the same (our headline). "Unweighted": every municipality counts the same |
| Points | Differences between percentages ("11 points", not "11%") |

Do not use "always-voters", "never-takers" or "strategic voters" in the text: we observe that
decliners refuse the ballot, not why.

---

## Format and length

- **Template:** the official PNAS template (two columns, line numbers, numbered references), like
  the example paper from last year.
- **Order:** Title, authors, Abstract, Keywords, Introduction, Literature review, Data,
  Methodology, Results, Discussion, Validity, Limitations, Conclusion, Data and AI statement,
  References. Everything else goes in a separate supplement ("SI Appendix").
- **Length:** at most **3,000 words**. Until the TA tells us what counts, we count the abstract and
  all sections, but not the title, captions, references and supplement.
- **Main text:** three figures and one table. No more.
- **Style:** short sentences. Past tense for what we did, present tense for what the results
  show. Say "elector-weighted" or "unweighted" whenever a number could be either. Never write
  "significant" without the number and its standard error or interval.

| Section | Words | Presented by |
|---|---:|---|
| Abstract | 180 | – |
| Introduction (with institutional background and policy relevance) | 420 | Pietro (part 1) |
| Literature review | 220 | Pietro (part 1) |
| Data | 280 | Francesco (part 2) |
| Methodology | 460 | Nicola (part 3) |
| Results | 600 | Nicola (part 3) |
| Discussion | 220 | Georgina (part 5) |
| Validity | 300 | Tommaso (part 4) |
| Limitations | 120 | Tommaso (part 4) |
| Conclusion | 90 | Georgina (part 5) |
| Data, code and AI statement | 60 | – |
| **Total** | **2,950** | |

---

## Section by section

Numbers are given as the paper should print them. The file in brackets is where each comes from.

### Abstract (180 words)

One paragraph, in this order:

1. The problem: a turnout quorum lets opponents win by abstaining. Who abstains?
2. The design: concurrent mayoral elections in Italy's June 2022 referendums; a panel of
   municipalities, 2016–2026; changes compared within province.
3. The findings: compliers 11 points less favourable to YES than regular voters; 15% of mayoral
   voters refuse the referendum ballot under the quorum, 0.2% without; no gap without a quorum.
4. The counterfactual: with a mayoral election everywhere, turnout just below the quorum; the
   decliners would have been pivotal.
5. The implication: a turnout quorum can hand the decision to a deliberate minority.

**Keywords:** direct democracy | turnout quorum | strategic abstention | concurrent elections | instrumental variables

### Introduction (420 words)

Includes the institutional background and the policy relevance.

**P1. Institutional background (about 120 words).** Article 75 of the Constitution: an
abrogative referendum is valid only if a majority of electors vote, and passes if a majority of
valid votes is YES. Constitutional referendums (Article 138) have no quorum. **[check]** Since
1997 only the 2011 referendums reached the quorum (Ministry of the Interior, historical results).
June 2022: five questions on the justice system, turnout 20.5% of all electors (Italy and
abroad), YES between 53.1% and 73.3% of valid votes.
*Numbers:* turnout 20.5%; YES Q1 53.1%, Q2 55.4%, Q3 73.3%, Q4 71.3%, Q5 71.6%
(`h4_full_turnout.csv`).

**P2. The puzzle (about 80 words).** A turnout quorum counts abstention as a NO, so opponents
may abstain on purpose, and parties sometimes ask their voters to stay home **[check: an example,
with source]**. Low turnout then mixes the indifferent and the opposed. The quorum is justified as
a protection against decisions taken by an uninterested minority; whether that is what it does
depends on who the abstainers are.

**P3. Our approach (about 100 words).** The mayoral elections on referendum day; the three groups
(regular voters, compliers, decliners); what we measure for each; the 2020 referendum without a
quorum as the comparison.

**P4. What we find (about 70 words).** The five findings of the one-page argument, briefly.

**P5. Why it matters (about 50 words).** Debates on lowering or abolishing the quorum, and on
holding referendums together with other elections ("election day") **[check: a source for
each]**. Our results show that even if a mayoral election had brought people to the polling
station everywhere, a turnout quorum could have given a deliberate minority the last word.

### Literature review (220 words)

Brief: three strands, one paragraph each, and what we add.

**L1. Concurrent elections raise turnout.** Studies of Italian municipalities show that holding
elections on the same day raises turnout (Cantoni, Gazzè and Schafer 2021; Armillei and
Cavallotti 2021). We replicate Armillei and Cavallotti: their turnout effect (+24.3 points) and
ours on their sample (+24.5) match (`replication_ac_table2.csv`). We use concurrency as a tool to
see who abstains, not as the object of study.

**L2. Who are the marginal voters?** Whether higher turnout would change outcomes depends on how
occasional voters differ from regular ones (Fowler 2015; Kogan, Lavertu and Peskowitz 2018).
Turnout shocks have been used to profile them, for example in the 2018 Dutch referendum (Rienks,
Allers and Jong-A-Pin 2025). Instrumental-variable designs identify the characteristics and
outcomes of compliers (Imbens and Rubin 1997; Abadie 2003), which is what we do.

**L3. Quorums and abstention.** Theory shows that a turnout quorum gives opponents an incentive to
abstain, and can make a proposal pass because opponents vote (the "no-show paradox"; Côrte-Real
and Pereira 2004; Herrera and Mattozzi 2010; Aguiar-Conraria and Magalhães 2010). Italian parties
learned to use abstention against referendums (Uleri 2002).

**What we add.** To our knowledge, no study measures ballot refusal at concurrent elections, or
compares abstainers' preferences with and without a quorum. We do both with official data.

### Data (280 words)

**D1. Sources (about 120 words).** Official results by municipality from the Ministry of the
Interior (Eligendo): eight referendums from 2009 to 2026 and municipal elections from 2009 to
2025, including the number of people who voted for mayor. Regional sources for the
special-statute regions in 2020. ISTAT (municipal codes, boundaries, altitude, population by age),
the Ministry of Economy and Finance (taxable income), the 2021 census (education), and the 2018
Chamber and 2019 European elections (party shares, turnout). All public; links in the README.

**D2. The panel (about 80 words).** 7,903 municipalities on 2022 boundaries; 167,459 rows (one per
municipality, referendum and question). Municipalities are matched across years by name and
ISTAT code, with a guard against mergers. National totals reproduce the Ministry's figures
(`data_verification.csv`).

**D3. Main sample and variables (about 80 words).** 6,496 municipalities of the ordinary-statute
regions present in all six referendums from 2016 to 2026: 744 elected a mayor on 12 June 2022 and
604 on 20 September 2020. Variables: turnout; YES, NO and blank or invalid ballots per elector;
YES share of valid votes; mayoral voters; decliners. Concurrent municipalities are smaller and
more often in the South (supplement, balance table).

### Methodology (460 words)

**M1. The comparison (about 100 words).** The instrument is Z = 1 if the municipality elected
its mayor on referendum day. The date of a mayoral election follows the five-year term of the
council (or an early dissolution), not the referendum. For every municipality we take the change
in each outcome between June 2022 and April 2016, when no municipality had a local election, and
compare concurrent and other municipalities of the same province. Equation:
ΔX_i = α_province + ρ_X · Z_i + ε_i, for X = turnout, YES, NO, blank or invalid (per elector).

**M2. From comparisons to groups (about 120 words).** The turnout effect is the complier share,
π = ρ_T. The compliers' YES share is θC = ρ_Y / (ρ_Y + ρ_N), the ratio of the effects on YES and
on valid votes. The regular voters' share is what remains in concurrent municipalities:
θA = (YES − ρ_Y) / (valid − ρ_Y − ρ_N). Ballot refusal needs no model: mayoral voters minus
referendum voters, over mayoral voters.

**M3. What must be true (about 100 words).**
(i) Without the mayoral election, concurrent and other municipalities of the same province would
have changed alike. Checked with an event study over seven referendums (2011–2026).
(ii) The mayoral election changes referendum votes only by bringing people to the polling station.
Checked with uncontested mayoral races, and with the 2020 referendum.
(iii) Nobody skips the referendum because of the mayoral election.
(iv) Refused ballots measure deliberate abstention, up to small differences between the two
electorates. Bounded by the 2020 rate of 0.2%.

**M4. Would the referendums have passed? (about 90 words).** Three steps, from the fewest
assumptions to the most. Where the mayoral election happened, we bound the decliners' vote: all
NO, then all YES. For universal concurrency, a Bayesian multilevel model predicts, for every
municipality without a mayoral election, the extra voters, YES and NO votes and decliners, from
area, size, its own last mayoral turnout, its usual referendum turnout (2011 and December 2016;
not April 2016, the starting point of the effects, which would add regression to the mean) and
its province, with partial pooling across the 84 provinces (Gelman and Hill 2007). It gives the
probability that the quorum is met and that YES wins. Voters abroad are left unchanged. For full
turnout, the breakdown value.

**M5. Inference (about 50 words).** Robust standard errors; bootstrap (999 resamples of
municipalities) for the ratios; province clustering as a check. Elector-weighted results first,
unweighted alongside. The primary 2022 outcome, the five questions pooled, was fixed in advance.

### Results (600 words)

**R1. The mayoral election brought people out (about 90 words).** Referendum turnout rose by
**37.1 points** (s.e. 0.7; elector-weighted), 38.9 unweighted (`main_estimates.csv`). Fig. 1:
before 2022 the two groups moved together (differences of at most 0.5 points); the jump appears
only in June 2022 (`event_study.csv`).

**R2. Who are the compliers? (about 150 words).** Table 1. In June 2022 (five questions pooled,
elector-weighted) compliers voted **57.5% YES**, regular voters **68.8%**: a gap of
**−11.3 points** (s.e. 1.5; 95% interval −13.6 to −7.7). Unweighted: −10.6 (0.9). On Q1 and Q2
the compliers split almost evenly (49.3% and 50.3% YES). Between 21% and 25% of compliers cast a
blank or invalid ballot, against 7% to 9% in 2020. In September 2020, without a quorum, the gap
is +7.4 (3.3; interval −0.7 to 11.8) elector-weighted and +0.1 (1.3) unweighted, and ranges from
−3.5 to +12.8 across specifications: no robust gap. The difference between the two referendums
is −18.7 points (3.5) elector-weighted and −10.7 (1.6) unweighted.
(`main_estimates.csv`, `quorum_contrast.csv`, `robustness_2020.csv`)

**R3. Who refuses the ballot? (about 120 words).** Fig. 2. In June 2022, **14.9%** of mayoral
voters refused the referendum ballot (753 municipalities); 16.3% in 2009 and 14.6% in 2025, but
**0.2%** in 2020 without a quorum (`ballot_refusal.csv`). Among the electors of concurrent
municipalities in 2022: 14% regular voters, 37% compliers, 9% decliners, 40% stayed home; in
2020: 54%, 19%, 0.2% and 27% (`decomposition.csv`). Refusal is lower where the centre-right,
which promoted the 2022 questions **[check: promoters]**, is stronger (`who_declines_2022.csv`).
It is not emigrants coming home to vote for mayor: it is 11.6% where few electors live abroad
(`ballot_refusal_by_electors_abroad.csv`).

**R4. The result holds (about 90 words).** Ten other specifications: −7.6 to −12.3 points
(elector-weighted). Even if the largest pre-existing difference seen in any other referendum hid
in June 2022, the gap would be −3.5 (`sensitivity_pretests.csv`). Negative in all seventeen
groups of municipalities (−3.4 to −16.6). Where the mayoral race had a single candidate, so no
campaign could sway referendum votes: −6.1 (2.7). Other quorum referendums: 2025, −20.7 (3.0);
2009, −8.4 (mayoral runoffs) and −9.9 (provincial runoffs). The closest study's estimate for 2020
reflects differences that already existed in 2016, and matches ours once each municipality is
compared with itself (`replication_ac_bridge.csv`).
(`robustness_2022.csv`, `heterogeneity_2022.csv`, `other_quorum_referendums.csv`)

**R5. Would the referendums have passed? (about 150 words).** Fig. 3.
*Where the mayoral election happened* (744 municipalities, observed): referendum turnout was
51.2%, above 50%, and 60.0% counting the decliners. YES won all five questions among
valid votes (51.0% to 68.9%). Counting every decliner as NO, Q1 and Q2 lose (42.5% and 43.6%) and
Q3 to Q5 still win (54.8% to 57.1%) (`h4_bounds_concurrent.csv`).
*Universal concurrency* (model): turnout 49.3% (Q1; 95% interval 48.5 to 50.0); probability of
reaching the quorum 0.02 to 0.04, depending on the question. YES would win all five questions
among valid votes (probability 1.00). With the decliners
taking the ballot, turnout would be 57.7%, and Q3 to Q5 would pass even if every decliner voted
NO (probability 1.00); Q1 and Q2 would fail. The same holds in every check: cities capped by
their own mayoral turnout, 48.5%; a simple version without the model, 49.0%; special-statute
regions left as they were, 45.6%; without province effects, 49.4%; with April 2016 turnout as
predictor, 49.4% (49.7%, probability of the quorum 0.20, if the province effects are dropped too;
SI) (`h4_universal_concurrency.csv`).
*Full turnout:* YES would lose Q3 to Q5 only if those who stayed home were less than 43% to 44%
YES, far below the compliers' 61% to 64%; Q1 and Q2 are toss-ups (breakdown 48% to 49%, compliers
49% to 50%) (`h4_full_turnout.csv`).

### Discussion (220 words)

**D1. The answer.** Two kinds of abstainers. The passive ones, brought out by the mayoral
election, are less favourable to YES and often indifferent (a quarter cast blank ballots). The
deliberate ones refuse the ballot, and they do so only when a quorum makes abstention count:
abstention as a strategy, in the field, as theory predicts.

**D2. The consequence.** Under a turnout quorum a minority can decide the outcome even if a
mayoral election brings people to the polling station everywhere. The quorum treats deliberate
abstainers as if they were part of an indifferent majority. (In the actual vote, with 20.5%
turnout, the quorum was out of reach whatever the decliners did: say so.)

**D3. Policy.** An approval quorum (a minimum share of all electors voting YES) removes the
incentive to abstain (Aguiar-Conraria and Magalhães 2010) **[check: Italian reform proposals]**.
Holding referendums with other elections ("election day") would not have saved the 2022
referendums on its own.

**D4. With respect to the literature.** Field evidence for what theory and laboratory studies
predict; it adds the preferences of marginal voters to the studies of concurrent elections.

### Validity (300 words)

All four types, as in the course. For each: the threat, what we did, what remains. About 75
words each.

- **Statistical conclusion validity.** Many municipalities give precise estimates, but nearby
  municipalities are not independent (province clustering as a check), the main quantities are
  ratios (bootstrap), and there are five questions (pooled outcome fixed in advance; all five
  reported). With 6,496 municipalities even tiny pre-existing differences are "significant": the
  sensitivity analysis shows they cannot explain the gap.
- **Internal validity.** The election calendar is not random. First differences remove fixed
  differences between municipalities; province fixed effects remove regional shocks; the event
  study shows no differences before 2022. Mayoral campaigns could sway regular voters: the gap
  remains in uncontested races, and it is absent without a quorum.
- **Construct validity.** Compliers are a specific kind of abstainer: those who vote when it costs
  nothing. Decliners are measured by comparing two electorates that differ slightly (EU citizens
  vote for mayor; the 2020 rate of 0.2% bounds the difference). We observe that decliners refuse
  the ballot, not why: "deliberate", not "strategic", in the text.
- **External validity.** Concurrent municipalities are smaller and more often in the South
  (elector weights). One country and low-salience questions; but the same patterns in 2009 and
  2025. The universal-concurrency scenario extrapolates to large cities that did not vote (checked
  by capping cities at their own mayoral turnout).

### Limitations (120 words)

- Aggregate data: we identify the shares of groups, not individual motives.
- The decliners' vote is never observed: we report bounds, not a point estimate.
- The universal-concurrency scenario relies on a model and on the assumption that municipalities
  without a mayoral election would have reacted like similar ones that had one.
- In Sicily and Friuli-Venezia Giulia, which municipalities voted for mayor is inferred from their
  turnout jump (right for 98.5% of municipalities where we know the answer).
- Small pre-existing differences remain in some years.

### Conclusion (90 words)

Three or four sentences: the answer to the title; what it means for quorum rules; what
individual-level data (surveys on why people refuse the ballot) and other countries with quorums
could add.

### Data, code and AI statement (60 words)

All data are public. Code, data and instructions to reproduce every number:
https://github.com/nicolaaldieri/Referendum-IV. State which AI tool we used and for what (for
example: writing and checking code, organising the data processing, drafting); state that all
numbers and references were checked by the authors. **To be finalised by the group.**

---

## Figures and table

| | Content | File | Caption, in short |
|---|---|---|---|
| Fig. 1 | Event study, 2011–2026 | `output/figures/fig1_event_study.pdf` | Concurrent and other municipalities move together before June 2022; turnout jumps only when the mayoral election coincides with the referendum |
| Fig. 2 | Ballot refusal in four referendums | `output/figures/fig2_ballot_refusal.pdf` | About 15% of mayoral voters refuse the referendum ballot when a quorum applies (2009, 2022, 2025), 0.2% when it does not (2020) |
| Fig. 3 | Would the referendums have passed? | `output/figures/fig3_outcome.pdf` | Universal concurrency: turnout just below the quorum; with the decliners voting, three questions pass even if every decliner votes NO |
| Table 1 | Compliers and regular voters, 2022 and 2020 | `main_estimates.csv`, `quorum_contrast.csv` | Turnout effect, YES shares of compliers and regular voters, gap; elector-weighted and unweighted |

---

## Supplementary material (SI Appendix)

Not counted in the 3,000 words.

1. Data construction and checks (`data_verification.csv`, `check_reproduction.csv`)
2. Balance between concurrent and other municipalities (`balance_2022.csv`, `balance_2020.csv`)
3. Event study for 2020, raw means (`figS_event_study_2020`, `figS_raw_means`)
4. Robustness and sensitivity (`robustness_2022.csv`, `robustness_2020.csv`, `sensitivity_pretests.csv`, `figS_robustness`)
5. Groups of municipalities and who declines (`heterogeneity_2022.csv`, `who_declines_2022.csv`, `figS_heterogeneity`)
6. The 2009 and 2025 quorum referendums (`other_quorum_referendums.csv`)
7. Replication of Armillei and Cavallotti (2021) (`replication_ac_*.csv`)
8. The Bayesian model: specification, priors, convergence, Stan check, prior check, coefficients;
   the same model without province effects, and with April 2016 turnout as predictor (why we do
   not use it: regression to the mean) (`bayes_*.csv`, `h4_universal_concurrency.csv`)
9. Which municipalities voted for mayor in Sicily and Friuli-Venezia Giulia (`h4_special_statute.csv`)
10. How to reproduce everything (README)

---

## References

Candidates. **Nothing goes in the paper before someone has opened the original and ticked it
here.** PNAS style: numbered in order of first citation.

| Reference | Used for | Checked |
|---|---|---|
| Constitution of the Italian Republic, Articles 75 and 138 | The quorum rules | ☐ |
| Ministry of the Interior, Eligendo (official results) | Data; history of the quorum | ☐ |
| Ministry of the Interior, instructions for the 2022 polling stations | That a refused ballot does not count toward the quorum | ☐ (open item: find the official text) |
| Armillei, F. and Cavallotti, E. (2021), BAFFI CAREFIN Working Paper 164 | Concurrent elections, 2020; replicated | ☐ |
| Cantoni, E., Gazzè, L. and Schafer, J. (2021), European Journal of Political Economy | Concurrent elections raise turnout | ☐ |
| Fowler, A. (2015), Political Science Research and Methods | Marginal voters | ☐ |
| Rienks, Allers and Jong-A-Pin (2025), Public Choice | A turnout shock used to profile marginal voters, 2018 Dutch referendum | ☐ |
| Kogan, Lavertu and Peskowitz (2018), American Journal of Political Science | Who votes when turnout changes | ☐ |
| Imbens, G. and Rubin, D. (1997), Review of Economic Studies | Outcomes of compliers | ☐ |
| Abadie, A. (2003), Journal of Econometrics | Characteristics of compliers | ☐ |
| Angrist, J., Imbens, G. and Rubin, D. (1996), Journal of the American Statistical Association | Instrumental variables, compliers | ☐ |
| Côrte-Real, P. and Pereira, P. (2004), Social Choice and Welfare | No-show paradox | ☐ |
| Herrera, H. and Mattozzi, A. (2010), Journal of the European Economic Association | Quorum and turnout, theory | ☐ |
| Aguiar-Conraria, L. and Magalhães, P. (2010), Public Choice | Quorum rules and turnout | ☐ |
| Uleri, P. V. (2002), European Journal of Political Research | Abstention in Italian referendums | ☐ |
| Manski, C. (1990), American Economic Review, Papers and Proceedings | Bounds | ☐ |
| Gelman, A. and Hill, J. (2007), *Data Analysis Using Regression and Multilevel/Hierarchical Models* | Multilevel model | ☐ |
| Shadish, W., Cook, T. and Campbell, D. (2002), *Experimental and Quasi-Experimental Designs* | The four validity types | ☐ |

---

## Before we submit

- [ ] Word count at or under 3,000, counted as the TA says
- [ ] Every number in the text found in the file listed next to it
- [ ] Every reference opened, checked and ticked above
- [ ] The four validity types each have their own paragraph
- [ ] AI statement agreed by the group
- [ ] Author names, captions, figure and table numbers, supplement references
- [ ] Slides: 12 minutes, five parts in the order of the presentation table in the README

**Questions for the TA (24 November):**

1. Do the abstract, captions, references and supplement count toward the 3,000 words?
2. Is the reframed question ("who abstains: the indifferent or the opposed?") fine with respect
   to the abstract we submitted?
3. Is a separate supplement (SI Appendix) welcome, and is there a page limit?

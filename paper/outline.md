# Paper outline

**The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums**

Nicola Aldieri, Tommaso Maria Bertolusso, Pietro De Giosa, Francesco Litterio, Georgina Margaret Smiles.
Bocconi University, Foundations of Social Sciences, Module I, Group 13 (Class 21), 2026–2027.

This is the plan of the final report: what each section says, how long it is, which numbers it
uses and where they come from, and which references support it. It is written so that everyone
can draft a section from it.

**How to use it**

1. Read [The argument on one page](#the-argument-on-one-page) first. Every section serves it.
2. Use only the numbers listed here. Each comes with the file in `output/tables/` that produces
   it, so it can be checked. If you need a number that is not here, ask Nicola.
3. Use the words in the [glossary](#glossary) exactly as written, everywhere.
4. Cite only the [references](#references) listed here. Each has been checked against the
   original; tick the last column once you have opened it yourself (course rule: AI-found
   references must be verified by us).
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
20.5% of all electors (Italy and abroad), far below the 50% quorum, although YES won 53% to 73%
of valid votes. That same day, 744 municipalities of our main sample also elected their mayor.
The mayoral election brought people to the polling station at no extra cost, and once there each
of them could take the referendum ballot or refuse it. Comparing these municipalities with the
others of the same province, before and after, separates three groups among the people who came:

- **regular voters**, who vote in the referendum anyway;
- **compliers**, who voted in the referendum only because they were there for the mayor
  (passive abstainers, normally);
- **decliners**, who voted for mayor but refused the referendum ballot (deliberate abstainers).
  A refused ballot is not counted toward the quorum (Ministry of the Interior, Circular 62/2022).

**What we find.**

1. The mayoral election raised referendum turnout by **37 points**.
2. Compliers were **11 points less favourable to YES** than regular voters (57.5% against
   68.8%), and one in five of them cast a blank or invalid ballot.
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
| Breakdown value | At full turnout, the YES share among those who stayed home at which YES and NO would tie |
| Elector-weighted | Every elector counts the same (our headline). "Unweighted": every municipality counts the same |
| Points | Differences between percentages ("11 points", not "11%") |

Do not use "always-voters", "never-takers" or "strategic voters" in the text: we observe that
decliners refuse the ballot, not why. Say "deliberate abstainers".

---

## Format and length

- **Template:** the official PNAS research-report template from Overleaf, "Template for
  preparing your research report submission to PNAS using Overleaf (2025)" (`pnas-new.cls`
  with `\templatetype{pnasresearcharticle}`): two columns, margin line numbers, numbered
  references.
- **Look** (decided 18 November): the same as the course's PNAS-format reports of past years.
  The 2025 template looks different, so a block of lines in the preamble overrides it; the
  template's own files stay unchanged. Nicola has the block.
  - US letter page; two equal columns of text from the first page.
  - Helvetica at 9 pt for the text; the title (22 pt) and the section headings in orange;
    authors in bold; subsection headings in bold italic, run into their paragraph.
  - The abstract in bold and the keywords in the first column, as wide as the column.
  - At the foot of the right column of page 1: "Author affiliations", a rule, and the course and
    group.
  - No logo. The footer keeps the template's line, as past reports did ("PNAS — date — vol. XXX —
    no. XX — 1 of 5"), with the authors' surnames on later pages.
  - No Significance box: the course does not ask for one and it would cost about 100 words.
    Leave out `\significancestatement`. The 2025 template keeps the right column of page 1 for
    that box, so without it the column stays empty unless the preamble restores two equal
    columns.
  - Turn off the DRAFT watermark with `\setboolean{displaywatermark}{false}` in the preamble.
  - Remove `\bibsplit`: with our figures it pushes the references onto the wrong page.
  - Leave out the author-contributions and corresponding-author fields.
- **Order:** Title, authors, Abstract, Keywords, Introduction (no heading: PNAS asks that it be
  implied), Literature review, Data, Methodology, Results, Discussion, Validity, Limitations,
  Conclusion, Data, code and use of AI, References. Everything else goes in a separate
  supplement ("SI Appendix").
- **Length:** at most **3,000 words**. Until the TA tells us otherwise, we count the abstract
  and every section with its heading, but not the title, authors, keywords, captions, the table,
  the references and the supplement. Count with `texcount` on the abstract and on the text from
  the Introduction to the end of the AI statement.
- **Main text:** three figures and one table. No more. Figures and the table are two columns
  wide (`figure*`, `table*`); place each in the source near its first mention so that it appears
  at the top of the next page.
- **Style:** short sentences. Past tense for what we did, present tense for what the results
  show. Say "elector-weighted" or "unweighted" whenever a number could be either. Never write
  "significant" without the number and its standard error or interval. Use a real minus sign
  for negative numbers (−11.3).

| Section | Words | Written and presented by |
|---|---:|---|
| Abstract | 190 | Nicola (when joining the parts) |
| Introduction (with institutional background and policy relevance) | 400 | Georgina (part 1) |
| Literature review | 220 | Georgina (part 1) |
| Data | 270 | Tommaso (part 2) |
| Methodology | 470 | Nicola (part 3) |
| Results | 640 | Nicola (part 3) |
| Discussion | 230 | Francesco (part 6) |
| Validity | 250 | Pietro (part 4) |
| Limitations | 105 | Tommaso (part 5) |
| Conclusion | 80 | Francesco (part 6) |
| Data, code and use of AI | 65 | Nicola (when joining the parts) |
| **Total** | **2,920** | |

---

## Section by section

Numbers are given as the paper should print them. The file in brackets is where each comes from.
Reference numbers like [R7] point to the [References](#references) table.

### Abstract (190 words)

One paragraph, in this order:

1. The problem: a turnout quorum lets opponents win by abstaining. Who abstains?
2. The design: June 2022 referendums held with mayoral elections in 744 municipalities; changes
   since 2016 compared within province; three groups (regular voters, compliers, decliners).
3. The findings: turnout +37 points; compliers 11.3 points less favourable to YES (57.5% against
   68.8%); 14.9% of mayoral voters refuse the ballot under the quorum, 0.2% without; no robust
   gap without a quorum.
4. The counterfactual: with a mayoral election everywhere, turnout 49.3%, just short of the
   quorum; with the decliners voting, three questions pass even if all of them vote NO.
5. The answer: most abstainers are lukewarm rather than opposed, but under a turnout quorum a
   deliberate minority can decide.

**Keywords:** direct democracy | turnout quorum | abstention | concurrent elections | instrumental variables

### Introduction (400 words)

Includes the institutional background and the policy relevance.

**P1. Institutional background (about 110 words).** Article 75 of the Constitution: 500,000
electors or five regional councils can call a referendum to repeal a law; it passes only if a
majority of valid votes is YES and a majority of all electors take part [R1]. Constitutional
referendums (Article 138) have no quorum. Low turnout voided 18 of the 53 questions put to voters
between 1970 and 2000 [R16], and 14 of the 18 abrogative questions since 2009: only the four of
June 2011 reached the quorum [R2] (`referendums_overview.csv`). On 12 June 2022 five questions
on the justice system, promoted by the League and the Radicals [R4], drew 20.5% of all electors
(Italy and abroad), although YES won 53.1% to 73.3% of valid votes (`h4_full_turnout.csv`; the
same totals are in the Ministry's Italy-plus-abroad file in `data/raw/referendum/referendum-20220612/`).

**P2. The puzzle (about 90 words).** A turnout quorum makes abstention count against a
proposal, so its opponents can win by staying home, and leaders sometimes invite them to: before
the June 2025 referendums the Prime Minister announced she would go to the polling station but
not take the ballots [R5]. Low turnout therefore mixes the indifferent with the opposed. Quorums
are defended as a guarantee that decisions reflect more than an interested minority [R20];
whether they do depends on who the abstainers are. But abstainers leave no ballot behind.

**P3. Our approach (about 110 words).** The mayoral elections on referendum day; refused ballots
are not counted toward the quorum [R3]; the three groups; the 2020 referendum, held with mayoral
elections but without a quorum, as the benchmark.

**P4. What we find (about 45 words).** Briefly: the 11-point gap, refusal under the quorum and
almost none without it, the decliners pivotal under universal concurrency.

**P5. Why it matters (about 45 words).** Holding referendums together with local elections
raises turnout, but in 2022 it would not have been enough; a turnout quorum, meant to protect the
majority, can hand a veto to the minority that abstains on purpose.

### Literature review (220 words)

Three short paragraphs, then what we add.

**L1. Concurrent elections raise turnout.** High-salience municipal elections raise turnout in
lower-salience provincial and European elections held the same day [R6]; the 2020 municipal and
regional elections raised turnout in the concurrent constitutional referendum, with a small effect
on the YES share [R7]. We replicate the latter (their turnout effect +24.25 points, ours on their
specification +24.48; `replication_ac_table2.csv`) and use concurrency as a way to observe
abstainers.

**L2. Marginal voters.** Whether higher turnout changes outcomes depends on how marginal voters
differ from regular ones: in the United States they lean Democratic [R8]; compulsory voting
raised support for leftist positions in Swiss referendums [R9]; election timing changes the age of
the electorate [R10]. Closest to us, Rienks et al. split the result of a 2018 Dutch referendum
into the votes of regular voters and of voters mobilized by a turnout shock [R11].
Instrumental-variable methods identify the share and outcomes of compliers [R12–R14].

**L3. Quorums and abstention.** A participation quorum rewards opponents for abstaining and can
make a proposal fail that would pass if its opponents voted: the no-show paradox [R17, R18].
Cross-national data [R19] and laboratory experiments [R20, R21] confirm that quorums depress
turnout and induce boycotts; Italian parties learned to use abstention against referendums [R16].

**What we add.** To our knowledge, no study has measured ballot refusal at the polling station,
or compared abstainers' preferences with and without a quorum using the same instrument. We do
both with official counts.

### Data (270 words)

**D1. Sources (about 100 words).** Official results by municipality from the Ministry of the
Interior (Eligendo) [R2]: eight referendums from 2009 to 2026 and every municipal election from
2009 to 2025, including mayoral voters. Regional records for the special-statute municipalities
that voted in 2020. ISTAT (codes, boundaries, altitude, population by age, 2021 census
education), the Ministry of Economy and Finance (taxable income), the 2018 general and 2019
European elections (party shares). All public; every file, its source and its fingerprint are in
`data/raw/MANIFEST.csv`.

**D2. The panel (about 60 words).** 7,903 municipalities on 2022 boundaries; 167,459 rows (one
per municipality, referendum and question). Linked across years by name and ISTAT code, with a
guard against mergers. National totals reproduce the Ministry's figures
(`data_verification.csv`).

**D3. Main sample and variables (about 110 words).** 6,496 municipalities of the fifteen
ordinary-statute regions present in all six referendums from 2016 to 2026 (the special-statute
regions run their own municipal elections): 744 elected a mayor on 12 June 2022 and 604 on 20–21
September 2020. Outcomes per elector: turnout; YES, NO and blank or invalid ballots; YES share of
valid votes. Decliners = mayoral voters minus referendum voters: a count, not an estimate.
Concurrent municipalities are somewhat larger and more often in the South, but their referendum
turnout and YES shares before 2022 are close to those of other municipalities of the same
province (`balance_2022.csv`).

### Methodology (470 words)

**M1. Design (about 100 words).** Z = 1 if the municipality elected its mayor on referendum day.
Councils serve five-year terms, so the date of a mayoral election follows the previous election
(or an early dissolution), not the referendum. For every municipality, the change in each outcome
between the referendum and a baseline with no local elections anywhere (April 2016 for 2022,
December 2016 for 2020), compared within province:
ΔX_i = α_province + ρ_X · Z_i + ε_i. For 2022 the primary outcome, fixed before estimation, pools
the five questions.

**M2. From comparisons to groups (about 90 words).** π = ρ_T; ρ_T = ρ_Y + ρ_N + ρ_B;
θC = ρ_Y / (ρ_Y + ρ_N), the instrumental-variable ratio [R12, R13]. Write it as the second stage of
two-stage least squares, ΔYES_i = α_province + θC · ΔValid_i + u_i, with ΔValid_i instrumented by
Z_i (one equation; it shows where the IV is); θA = (YES − ρ_Y) /
(valid − ρ_Y − ρ_N) in concurrent municipalities; gap = θC − θA. Ballot refusal needs no model.

**M3. Identifying assumptions (about 110 words).** (i) Parallel changes: tested with an event
study on the six other referendums since 2011. (ii) Exclusion: the mayoral election affects
referendum votes only by bringing electors to the polling station; checked with single-candidate
races and the no-quorum benchmark. (iii) Monotonicity: nobody skips the referendum because of
the mayoral election. (iv) Refusal measures deliberate abstention up to small differences between
the two electorates (EU citizens may vote for mayor; Italians abroad vote in referendums by
post), bounded by the 2020 rate of 0.2%.

**M4. Would the referendums have passed? (about 130 words).** Three steps, from the fewest
assumptions to the most. (1) Where the mayoral election happened, bound the decliners' vote: all
NO, then all YES [R15]. (2) Universal concurrency: a Bayesian multilevel model predicts, for every
municipality without a mayoral election, the extra voters, YES and NO votes and decliners, from
area × size, its own last mayoral turnout, its usual referendum turnout (2011 and December 2016;
not April 2016, the baseline of the effects, which would add regression to the mean) and its
province, with partial pooling across 84 provinces [R22]; Gibbs sampler checked against Stan
[R23, R24]; voters abroad unchanged. (3) Full turnout: the breakdown value.

**M5. Inference (about 40 words).** Robust standard errors; bootstrap (999 resamples of
municipalities) for θA and the gap; province clustering as a check. Elector-weighted first,
unweighted alongside.

### Results (640 words)

**R1. The mayoral election brought people out (about 70 words).** Referendum turnout rose by
**37.1 points** (s.e. 0.7; elector-weighted), 38.9 unweighted (`main_estimates.csv`). Fig. 1:
in the referendums without concurrent local elections the two groups moved together: turnout and
YES shares differed by at most 0.5 points in the three earlier referendums and 1.3 in the two
later ones (`event_study.csv`).

**R2. Compliers are less favourable to YES (about 160 words).** Table 1. Five questions pooled,
elector-weighted: compliers **57.5% YES**, regular voters **68.8%**, gap **−11.3 points** (s.e.
1.5; 95% interval −13.6 to −7.7); unweighted −10.6 (0.9). Negative on every question, from −5.5
(Q1) to −15.2 (Q4); on Q1 and Q2 compliers split almost evenly (49.3% and 50.3%). One complier in
five (21%) cast a blank or invalid ballot, against one in fourteen (7%) in 2020. In September
2020, without a quorum: +7.4 (3.3; interval −0.7 to 11.8) elector-weighted, +0.1 (1.3)
unweighted, from −3.5 to +12.8 across eleven specifications: no robust gap. Difference between
the two gaps: −18.7 points (3.5) elector-weighted, −10.7 (1.6) unweighted.
(`main_estimates.csv`, `quorum_contrast.csv`, `robustness_2020.csv`)

**R3. One mayoral voter in seven refuses the ballot (about 130 words).** Fig. 2. In June 2022,
**14.9%** of the 3.74 million mayoral voters in the 753 concurrent ordinary-statute
municipalities refused the referendum ballot; 16.3% in 2009 and 14.6% in 2025 (quorum), **0.2%**
in 2020 (no quorum) (`ballot_refusal.csv`). Of every 100 electors in 2022 concurrent
municipalities: 14 regular voters, 37 compliers, 9 decliners, 40 stayed home; in 2020: 54, 19,
0.2 and 27 (`decomposition.csv`). Not emigrants coming home to vote for mayor: 11.6% where fewest
electors live abroad (`ballot_refusal_by_electors_abroad.csv`). Lower where the centre-right,
whose League promoted the questions, was stronger in 2018: −4.5 points per standard deviation
(`who_declines_2022.csv`, weighted by mayoral voters).

**R4. Robustness (about 120 words).** Ten other specifications: −7.6 to −12.3 points
(elector-weighted; `robustness_2022.csv`). Worst case for pre-existing differences: −3.5
(`sensitivity_pretests.csv`). Negative in all seventeen groups (−3.4 to −16.6), including
single-candidate races, where no campaign could sway referendum votes: −6.1 (2.7)
(`heterogeneity_2022.csv`). Other quorum referendums: 2025, −20.7 (3.0); 2009, −8.4 and −9.9
(`other_quorum_referendums.csv`). The closest study's 2020 estimate reflects differences that
predate 2020 (its specification "finds" an effect on the December 2016 vote: +1.0 point on
turnout) and matches ours once each municipality is compared with itself
(`replication_ac_placebo.csv`, `replication_ac_bridge.csv`).

**R5. Would the referendums have passed? (about 160 words).** Fig. 3.
*Where the mayoral election happened* (744 municipalities, observed): turnout 51.2%, 60.0%
counting the decliners; YES won all five among valid votes (51.0% to 68.9%). Counting every
decliner as NO, Q1 and Q2 lose (42.5% and 43.6%), Q3 to Q5 still win (54.8% to 57.1%)
(`h4_bounds_concurrent.csv`).
*Universal concurrency* (model): turnout 49.3% (Q1; 95% interval 48.5 to 50.0); probability of
the quorum 0.02 to 0.04 by question; YES wins all five among valid votes (probability 1.00). With
the decliners taking the ballot: 57.7%, and Q3 to Q5 pass even if every decliner votes NO. Below
50% in every check (45.6% to 49.7%), including caps on large cities, a version without the model,
and the model without province effects or with April 2016 turnout as predictor (highest
probability of the quorum, 0.20) (`h4_universal_concurrency.csv`).
*Full turnout:* YES would lose Q3 to Q5 only if those who stayed home were less than 43% to 44%
favourable, far below the compliers' 61% to 64%; Q1 and Q2 are toss-ups (`h4_full_turnout.csv`).

### Discussion (230 words)

**D1. The answer.** Two kinds of abstainers. The passive ones, brought out by the mayoral
election, are less favourable to YES and often indifferent (one in five blank or invalid), yet
they supported three questions and split evenly on two. The deliberate ones refuse the ballot,
almost only when a quorum makes abstention count. The silent majority was lukewarm, not opposed;
the opposition was concentrated in a deliberate minority.

**D2. The consequence.** Under universal concurrency, refusing the ballot would have kept
turnout below the quorum, whereas voting NO would have let three questions pass: the no-show
paradox [R17, R18], observed in the field. In the actual vote, with 20.5% turnout, the quorum was
out of reach whatever the decliners did: say so.

**D3. Implications.** Holding referendums with local elections everywhere would have raised
turnout to just below the quorum, not above it. An approval quorum (a minimum share of all
electors voting YES) discourages turnout less than a participation quorum in the laboratory
[R20]. Field evidence on quorum-induced abstention, so far documented mostly in theory,
cross-national data and the laboratory.

### Validity (250 words)

All four types [R25]: the threat, what we did, what remains. About 60 words each.

- **Statistical conclusion validity.** Nearby municipalities are not independent (province
  clustering barely changes the standard error of the gap); the main quantities are ratios
  (bootstrap); five questions (pooled outcome fixed in advance; all five reported). With 6,496
  municipalities tiny pre-existing differences are detectable; the sensitivity analysis shows
  they cannot explain the gap.
- **Internal validity.** The election calendar is not random (larger, more southern
  municipalities). First differences, province fixed effects, the event study; the calendar alone
  as instrument gives a similar gap (−9.8; `robustness_2022.csv`). Mayoral campaigns could sway
  regular voters: the gap remains in uncontested races and is absent without a quorum.
- **Construct validity.** Compliers are those who vote when voting costs nothing. Refusal
  compares two electorates that differ slightly (bounded by 0.2% in 2020). We observe that
  decliners refuse the ballot, not why: "deliberate", not "strategic".
- **External validity.** Concurrent municipalities are not a random sample (elector weights);
  universal concurrency extrapolates to large cities (capped in a check). One country, but refusal
  under a quorum recurs in 2009 and 2025, and participation quorums exist elsewhere [R19].

### Limitations (105 words)

- Aggregate counts identify the shares of groups, not individual motives.
- The decliners' votes are never observed: bounds, not a point estimate.
- Universal concurrency is a scenario: municipalities without a mayoral election are assumed to
  react like similar ones that had one.
- In Sicily and Friuli-Venezia Giulia concurrency is inferred from turnout jumps (right for
  98.5% of municipalities where the answer is known; `h4_special_statute.csv`).
- Small pre-existing differences remain in some years.
- The 2020 benchmark differs from 2022 in topic and salience, not only in the quorum.

### Conclusion (80 words)

The answer to the title (mostly the lukewarm, not the opposed); a deliberate minority refuses the
ballot when, and almost only when, abstention counts, and under a turnout quorum it can decide;
what surveys on why people refuse the ballot, and other countries with quorums, could add.

### Data, code and use of AI (65 words)

All data are public. Code, data and instructions to reproduce every number:
https://github.com/nicolaaldieri/Referendum-IV. State the AI tool (Claude, Anthropic) and what we
used it for (writing and debugging code, locating and checking data sources, drafting and editing
text), and that every number was checked against the code output and every reference and factual
claim against its original source. **To be agreed by the group, and true when we submit.**

---

## Figures and table

All four are two columns wide.

| | Content | File | Caption, in short |
|---|---|---|---|
| Fig. 1 | Event study, 2011–2026 | `output/figures/fig1_event_study.pdf` | Concurrent and other municipalities moved together in every referendum without a concurrent mayoral election; turnout jumps only in June 2022 |
| Table 1 | Compliers and regular voters, 2022 and 2020 | `main_estimates.csv`, `quorum_contrast.csv` | Complier share, YES shares of compliers and regular voters, gap with standard error and 95% interval, blank or invalid ballots, first-stage F; elector-weighted and unweighted |
| Fig. 2 | Ballot refusal in four referendums; the four groups of electors | `output/figures/fig2_ballot_refusal.pdf` | About one local-election voter in seven refuses the referendum ballot under a quorum (2009, 2022, 2025), 0.2% without (2020) |
| Fig. 3 | Would the referendums have passed? | `output/figures/fig3_outcome.pdf` | Universal concurrency: turnout just below the quorum (labels give P(quorum), the probability that turnout exceeds 50%); with the decliners voting, three questions pass even if every decliner votes NO |

---

## Supplementary material (SI Appendix)

Not counted in the 3,000 words. Tables and figures numbered S1, S2, … in the order below.

1. Data: sources, the eight referendums, how the panel is built and checked
   (`data/raw/MANIFEST.csv`, `data_verification.csv`, `check_reproduction.csv`,
   `referendums_overview.csv`)
2. Comparability: balance (`balance_2022.csv`, `balance_2020.csv`), the 2020 event study and raw
   averages (`figS_event_study_2020`, `figS_raw_means`), joint pretests (`event_study_pretests.csv`)
3. Compliers question by question (`main_estimates.csv`, `figS_complier_shares`)
4. Robustness and sensitivity (`robustness_2022.csv`, `robustness_2020.csv`,
   `sensitivity_pretests.csv`, `figS_robustness`)
5. Groups of municipalities and who refuses the ballot (`heterogeneity_2022.csv`,
   `figS_heterogeneity`, `who_declines_2022.csv`, `ballot_refusal.csv`,
   `ballot_refusal_by_electors_abroad.csv`)
6. The 2009 and 2025 quorum referendums (`other_quorum_referendums.csv`)
7. Replication of Armillei and Cavallotti (2021): their table, the placebo, the bridge to our
   estimate; 952 against 962 concurrent municipalities; their border design not replicated
   (`replication_ac_*.csv`)
8. Would the referendums have passed: bounds, universal concurrency with every check, full
   turnout (`h4_bounds_concurrent.csv`, `h4_universal_concurrency.csv`, `h4_full_turnout.csv`)
9. The Bayesian model: specification, priors, convergence, Stan check, prior check, coefficients,
   and the four versions (why not April 2016 turnout: regression to the mean) (`bayes_*.csv`)
10. Concurrency in Sicily and Friuli-Venezia Giulia (`h4_special_statute.csv`) [R26, R27]
11. Reproducibility: scripts in order, seeds, software versions, the raw-data check
    (`scripts/01_check_raw_data.R`)

---

## References

PNAS style: numbered in order of first citation. "Checked" says how each was verified on
18 November 2026 (DOI record at the publisher via Crossref, or the original document); the
abstract was read to confirm what we cite it for. **Tick the last column once you have opened
the reference yourself.**

| # | Reference | Used for | Checked | Opened by us |
|---|---|---|---|---|
| R1 | Costituzione della Repubblica Italiana, Articles 75 and 138 | The quorum rules | Text of Art. 75 | ☐ |
| R2 | Ministero dell'Interno, *Eligendo: archivio storico delle elezioni*, open data, https://elezionistorico.interno.gov.it/eligendo/opendata.php | Data; quorum since 2009 | Source of every election file | ☐ |
| R3 | Ministero dell'Interno, Direzione Centrale per i Servizi Elettorali (2022), Circolare n. 62/2022, "Consultazioni elettorali e referendarie di domenica 12 giugno 2022. Adempimenti degli uffici di sezione", 31 May 2022, section G, https://dait.interno.gov.it/documenti/circ-dait-062-servelet-31-05-2022.pdf | A refused ballot is not counted: "coloro che rifiutano le schede non dovranno essere conteggiati tra i votanti" | Original PDF read | ☐ |
| R4 | Il Post (2022), "I referendum sulla giustizia non hanno raggiunto il quorum", 12 June 2022 | Promoted by the League and the Radicals ("Erano stati promossi da Lega e Radicali") | Article read | ☐ |
| R5 | Il Post (2025), "Cosa vuol dire che Meloni va al seggio per i referendum ma non vota", 3 June 2025 | The Prime Minister: «Vado a votare, non ritiro la scheda» | Article read | ☐ |
| R6 | Cantoni, E., Gazzè, L., Schafer, J. (2021). Turnout in concurrent elections: evidence from two quasi-experiments in Italy. *European Journal of Political Economy* 70, 102035 | Concurrent elections raise turnout | doi:10.1016/j.ejpoleco.2021.102035 | ☐ |
| R7 | Armillei, F., Cavallotti, E. (2021). Concurrent elections and voting behaviour: evidence from an Italian referendum. BAFFI CAREFIN Working Paper 21164, Bocconi University | The 2020 referendum; replicated | RePEc record and abstract | ☐ |
| R8 | Fowler, A. (2015). Regular voters, marginal voters and the electoral effects of turnout. *Political Science Research and Methods* 3(2), 205–219 | Marginal voters lean Democratic (US) | doi:10.1017/psrm.2015.18 | ☐ |
| R9 | Bechtel, M. M., Hangartner, D., Schmid, L. (2016). Does compulsory voting increase support for leftist policy? *American Journal of Political Science* 60(3), 752–767 | Compulsory voting, Swiss referendums | doi:10.1111/ajps.12224 | ☐ |
| R10 | Kogan, V., Lavertu, S., Peskowitz, Z. (2018). Election timing, electorate composition, and policy outcomes: evidence from school districts. *American Journal of Political Science* 62(3), 637–651 | Election timing and who votes | doi:10.1111/ajps.12359 | ☐ |
| R11 | Rienks, H., Allers, M., Jong-A-Pin, R. (2025). Estimating the trade-off between higher turnout and a more representative election result. *Public Choice* 205(1–2), 237–264 | Decomposing a 2018 Dutch referendum into regular and mobilized voters | doi:10.1007/s11127-025-01278-1 | ☐ |
| R12 | Angrist, J. D., Imbens, G. W., Rubin, D. B. (1996). Identification of causal effects using instrumental variables. *Journal of the American Statistical Association* 91(434), 444–455 | Compliers | doi:10.1080/01621459.1996.10476902 | ☐ |
| R13 | Imbens, G. W., Rubin, D. B. (1997). Estimating outcome distributions for compliers in instrumental variables models. *Review of Economic Studies* 64(4), 555–574 | Outcomes of compliers | doi:10.2307/2971731 | ☐ |
| R14 | Abadie, A. (2003). Semiparametric instrumental variable estimation of treatment response models. *Journal of Econometrics* 113(2), 231–263 | Characteristics of compliers | doi:10.1016/S0304-4076(02)00201-4 | ☐ |
| R15 | Manski, C. F. (1990). Nonparametric bounds on treatment effects. *American Economic Review* 80(2), 319–323 | Bounds | EconBiz record | ☐ |
| R16 | Uleri, P. V. (2002). On referendum voting in Italy: YES, NO or non-vote? How Italian parties learned to control referendums. *European Journal of Political Research* 41(6), 863–883 | Abstention as a party strategy; 18 of 53 questions void, 1970–2000 | doi:10.1111/1475-6765.t01-1-00036 | ☐ |
| R17 | Côrte-Real, P. P., Pereira, P. T. (2004). The voter who wasn't there: referenda, representation and abstention. *Social Choice and Welfare* 22(2), 349–369 | No-show paradox | doi:10.1007/s00355-003-0219-9 | ☐ |
| R18 | Herrera, H., Mattozzi, A. (2010). Quorum and turnout in referenda. *Journal of the European Economic Association* 8(4), 838–871 | Quorum and turnout, theory | doi:10.1111/j.1542-4774.2010.tb00542.x | ☐ |
| R19 | Aguiar-Conraria, L., Magalhães, P. C. (2010). Referendum design, quorum rules and turnout. *Public Choice* 144(1–2), 63–81 | Quorums raise abstention, EU referendums 1970–2007 | doi:10.1007/s11127-009-9504-1 | ☐ |
| R20 | Aguiar-Conraria, L., Magalhães, P. C., Vanberg, C. A. (2016). Experimental evidence that quorum rules discourage turnout and promote election boycotts. *Experimental Economics* 19(4), 886–909 | Quorums in the lab; why quorums exist; approval quorum | doi:10.1007/s10683-015-9473-9 | ☐ |
| R21 | Hizen, Y. (2021). A referendum experiment with participation quorums. *Kyklos* 74(1), 19–47 | Strategic abstention in the lab | doi:10.1111/kykl.12256 | ☐ |
| R22 | Gelman, A., Hill, J. (2007). *Data Analysis Using Regression and Multilevel/Hierarchical Models*. Cambridge University Press | Multilevel model, partial pooling | doi:10.1017/CBO9780511790942 | ☐ |
| R23 | Carpenter, B., et al. (2017). Stan: a probabilistic programming language. *Journal of Statistical Software* 76(1) | The Stan check | doi:10.18637/jss.v076.i01 | ☐ |
| R24 | Vehtari, A., Gelman, A., Simpson, D., Carpenter, B., Bürkner, P.-C. (2021). Rank-normalization, folding, and localization: an improved R-hat for assessing convergence of MCMC. *Bayesian Analysis* 16(2), 667–718 | Convergence (R-hat) | doi:10.1214/20-BA1221 | ☐ |
| R25 | Shadish, W. R., Cook, T. D., Campbell, D. T. (2002). *Experimental and Quasi-Experimental Designs for Generalized Causal Inference*. Houghton Mifflin | The four validity types | Publisher record (book reviews) | ☐ |
| R26 | Regione Autonoma Friuli Venezia Giulia (2022). Decreto n. 1050/AAL del 5 aprile 2022 (elections in 33 municipalities on 12 June 2022) | SI only: official count, FVG | Original PDF read | ☐ |
| R27 | Tuttitalia, "Elezioni comunali 2022 in Sicilia" (120 municipalities on 12 June 2022) | SI only: count, Sicily | Page read | ☐ |

---

## Before we submit

- [ ] Word count at or under 3,000, counted as the TA says
- [ ] Every number in the text found in the file listed next to it
- [ ] Every reference opened by one of us and ticked above
- [ ] The four validity types each have their own paragraph
- [ ] AI statement agreed by the group and true
- [ ] Author names, captions, figure and table numbers, supplement references
- [ ] `Rscript 01_check_raw_data.R` reports every raw file unchanged
- [ ] Slides: 12 minutes, six parts in the order of the Team table in the README

**Questions for the TA (24 November):**

1. Do the abstract, captions, references and supplement count toward the 3,000 words?
2. Is the reframed question ("who abstains: the indifferent or the opposed?") fine with respect
   to the abstract we submitted?
3. Is a separate supplement (SI Appendix) welcome, and is there a page limit?
4. Like past reports, we keep the template's placeholder footer ("PNAS — vol. XXX — no. XX") and
   give the course and group in a note on page 1. Is that fine?

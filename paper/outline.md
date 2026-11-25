# Paper outline

**The Silent Majority? Concurrent Elections and Abstainers' Preferences in Italian Quorum Referendums**

Nicola Aldieri, Tommaso Maria Bertolusso, Pietro De Giosa, Francesco Litterio, Georgina Margaret Smiles.
Bocconi University, Foundations of Social Sciences, Module I, Group 13 (Class 21), 2026–2027.

> **25 November: the final report is written** ([`paper/report/main.pdf`](report/main.pdf)) and
> supersedes this plan where they differ (new introduction, Table 2, OLS, figures; see
> `docs/PROJECT_LOG.md`, Step 12). The plan is kept as the record of how the report was built.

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

**Revised on 23 November** after an independent review (see `docs/PROJECT_LOG.md`, Step 10):
every estimate now describes the electors of the concurrent municipalities, the decliners are
called what they are (a net shortfall between two official totals), and several claims are worded
more carefully. **Use the numbers and wording below, not those of the briefing slides of 19 November.**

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
The mayoral election brought people to the polling station at little extra cost, and once there each
of them could take the referendum ballot or refuse it. Comparing these municipalities with the
others of the same province, before and after, separates three groups among the people who came:

- **regular voters**, who vote in the referendum anyway;
- **compliers**, who voted in the referendum only because they were there for the mayor
  (passive abstainers, normally);
- **decliners**, who came to vote for mayor but did not take the referendum ballot. We measure
  them as mayoral voters minus referendum voters in the same municipality (a *net shortfall*:
  there is no record of who refused). A refused ballot is not counted toward the quorum
  (Ministry of the Interior, Circular 62/2022).

**What we find.**

1. The mayoral election raised referendum turnout by **36 points** (elector-weighted).
2. Compliers' valid ballots were **14 points less favourable to YES** than regular voters'
   (56.4% against 70.4%); one in five compliers cast a blank or invalid ballot.
3. Referendum voters were **15%** fewer than mayoral voters. In 2020, in a referendum without a
   quorum, the shortfall was only **0.2%**. This is consistent with deliberate abstention that
   appears when a quorum makes abstaining count (aggregate totals cannot show motives).
4. Without a quorum (2020) there is **no robust difference** between compliers and regular voters.
   The two years differ in more than the quorum, so this contrast is suggestive, not causal.
5. In a model-based scenario in which every municipality elected its mayor that day, median
   turnout would have stopped at about **49%**, just short of the quorum. Had the missing ballots
   been cast, it would have been about **58%**: three of the five questions would then have passed
   even if every decliner had voted NO.

**The answer to the title.** The abstainers that a local election brings out are not a silent
majority against the proposals: their valid ballots were less favourable to YES than regular
voters', but they did not reject the proposals. They are about four in ten of those who would otherwise stay home; the others remain
unobserved. Referendum voters fall short of mayoral voters, almost only under a quorum, and in the
scenario that shortfall decides the outcome: the "no-show paradox" that theory predicts. In the
actual vote (20.5% turnout) it was not decisive.

---

## Glossary

| Term | Meaning (use exactly these words) |
|---|---|
| Quorum | The rule that an abrogative referendum is valid only if more than 50% of all electors vote, including electors abroad |
| Concurrent municipality | A municipality that elected its mayor on the referendum day |
| Regular voters | People who vote in the referendum anyway |
| Compliers | People who voted in the referendum only because the mayoral election brought them to the polling station |
| Decliners | People who came to vote for mayor but did not take the referendum ballot, measured as mayoral voters minus referendum voters (a net shortfall) |
| Ballot refusal (rate) | Decliners as a share of mayoral voters (the shortfall rate) |
| Complier share, π | The extra referendum turnout caused by the mayoral election, as a share of electors |
| θC, θA | The YES share of valid votes among compliers (θC) and among regular voters (θA). Say "compliers' valid ballots" when precision matters: counting blank ballots, 44.7% of compliers' ballots were YES |
| Gap | θC − θA. Negative: compliers are less favourable to YES |
| Universal concurrency | The scenario in which every Italian municipality elects its mayor on referendum day |
| Breakdown value | At full turnout, the YES share among those who stayed home at which YES and NO would tie |
| Elector-weighted | Every elector of the concurrent municipalities counts the same (our headline). "Unweighted": every concurrent municipality counts the same. Either way, each concurrent municipality is compared with the others of its province |
| Points | Differences between percentages ("11 points", not "11%") |

Do not use "always-voters", "never-takers" or "strategic voters" in the text: we observe that
fewer people took the referendum ballot, not who refused it or why. Do not write that decliners
are "a count, not an estimate" or that "we observe everyone who came". Do not write that most
abstainers in general are lukewarm: we identify only those a local election brings out. Do not
call compliers "lukewarm" or decliners "deliberate" as a fact: describe the vote pattern and the
net shortfall, and give deliberate refusal as one reading of it.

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
  - No logo. The footer reads "PNAS — date — 1 of 5", with the authors' surnames on later pages
    (the template's "vol. XXX — no. XX" placeholders were removed on 19 November).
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
  for negative numbers (−14.0).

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
| Data, code and use of AI | 75 | Nicola (when joining the parts) |
| **Total** | **2,930** | |

---

## Section by section

Numbers are given as the paper should print them. The file in brackets is where each comes from.
Reference numbers like [R7] point to the [References](#references) table.

### Abstract (190 words)

One paragraph, in this order:

1. The problem: a turnout quorum lets opponents win by abstaining. Who abstains?
2. The design: June 2022 referendums held with mayoral elections in 744 municipalities; changes
   since 2016 compared within province; compliers identified, decliners measured as the shortfall
   of referendum voters relative to mayoral voters.
3. The findings: turnout +36 points; compliers' valid ballots 14.0 points less favourable to YES
   (56.4% against 70.4%); referendum voters 14.9% fewer than mayoral voters under the quorum,
   0.2% without; no robust gap without a quorum.
4. The scenario (model-based): with a mayoral election everywhere, median turnout 49.3%, just
   short of the quorum; had the missing ballots been cast, three questions pass even if all are NO.
5. The answer: abstainers mobilized by local elections voted less favourably than regular voters
   but did not reject the proposals, and under a turnout quorum not taking the ballot can decide.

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
Q3 asked to end magistrates' switches between judging and prosecuting functions ("separazione delle
funzioni dei magistrati", DPR of 6 April 2022): call it "separation of functions", not "of careers".

**P2. The puzzle (about 90 words).** A turnout quorum makes abstention count against a
proposal, so its opponents can win by staying home, and leaders sometimes invite them to: before
the June 2025 referendums the Prime Minister announced she would go to the polling station but
not take the ballots [R5]. Low turnout therefore mixes the indifferent with the opposed. Quorums
are defended as a guarantee that decisions reflect more than an interested minority [R20];
whether they do depends on who the abstainers are. But abstainers leave no ballot behind.

**P3. Our approach (about 110 words).** The mayoral elections on referendum day; refused ballots
are not counted toward the quorum [R3]; the three groups (decliners measured by how far referendum
voters fall short of mayoral voters); the 2020 referendum, held with mayoral elections but without
a quorum, as the benchmark.

**P4. What we find (about 45 words).** Briefly: the 14-point gap in compliers' valid ballots, a
shortfall of one in seven under the quorum and almost none without it, and, in the scenario with a
mayoral election everywhere, the shortfall rather than NO votes deciding the outcome.

**P5. Why it matters (about 45 words).** Holding referendums together with local elections
raises turnout, but in 2022 it would probably not have been enough; a turnout quorum, meant to
protect the majority, can hand a veto to those who abstain on purpose.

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

**What we add.** To our knowledge (a literature search, not an exhaustive one), no study has
measured how far referendum voters fall short of voters in a concurrent election, or compared abstainers' preferences with and
without a quorum using the same instrument. We do both with official municipal totals.

### Data (270 words)

**D1. Sources (about 100 words).** Official results by municipality from the Ministry of the
Interior (Eligendo) [R2]: eight referendums from 2009 to 2026 and every municipal election from
2009 to 2025, including mayoral voters. Regional records for the special-statute municipalities
that voted in 2020 and 2022. ISTAT (codes, boundaries, altitude, population by age, 2021 census
education), the Ministry of Economy and Finance (taxable income), the 2018 general and 2019
European elections (party shares). All public; every file, its source and its fingerprint are in
`data/raw/MANIFEST.csv`.

**D2. The panel (about 60 words).** 7,903 municipalities on 2022 boundaries; 167,459 rows (one
per municipality, referendum and question). Linked across years by name and ISTAT code; a link
through the code is accepted only if the electorate on the pre-merger side is at most 10% smaller,
which keeps merged municipalities apart. National totals reproduce the Ministry's figures, and in
every row voters = YES + NO + blank + invalid (`data_verification.csv`).

**D3. Main sample and variables (about 110 words).** 6,496 municipalities of the fifteen
ordinary-statute regions present in all six referendums from 2016 to 2026 (the special-statute
regions run their own municipal elections): 744 elected a mayor on 12 June 2022 and 604 on 20–21
September 2020. Outcomes per elector of the referendum: turnout; YES, NO and blank or invalid
ballots; YES share of valid votes. Decliners = mayoral voters minus referendum voters. With no
record of who refused, this net shortfall equals the number of refusals only if nobody voted in
the referendum alone; it is negative in 3 of 753 concurrent municipalities in 2022 and 149 of 606
in 2020 (`ballot_refusal.csv`). Concurrent municipalities are somewhat larger and more often in
the South; before 2022 their referendum turnout and YES shares were within one point of those of
other municipalities of the same province (`balance_2022.csv`).

### Methodology (470 words)

**M1. Design (about 110 words).** Z = 1 if the municipality elected its mayor on referendum day.
Councils serve five-year terms, so the date of a mayoral election follows the previous election
(or an early dissolution), not the referendum. For every municipality, the change in each outcome
between the referendum and a baseline with no local elections anywhere (April 2016 for 2022,
December 2016 for 2020), compared within province:
ΔX_i = α_province + ρ_X · Z_i + ε_i. In each province the other municipalities are weighted to
the electorate of its concurrent ones, so ρ_X averages the province comparisons over the
concurrent municipalities, and every quantity refers to the same electors. For 2022 the primary
summary pools the five questions: a choice made when planning the preliminary analysis, not
preregistered (do not write "fixed in advance"); every question is reported.

**M2. From comparisons to groups (about 90 words).** π = ρ_T; ρ_T = ρ_Y + ρ_N + ρ_B;
θC = ρ_Y / (ρ_Y + ρ_N), the instrumental-variable ratio [R12, R13]. Write it as the second stage of
two-stage least squares, ΔYES_i = α_province + θC · ΔValid_i + u_i, with ΔValid_i instrumented by
Z_i (one equation; it shows where the IV is); θA = (YES − ρ_Y) / (valid − ρ_Y − ρ_N) in concurrent
municipalities, with the same weights; gap = θC − θA. The net-shortfall rate is (L − V)/L; reading it as refusal needs assumption (iv).

**M3. Identifying assumptions (about 120 words).** (i) Parallel changes in turnout and in YES, NO
and blank votes per elector: tested with an event study on the six other referendums since 2011.
(ii) Exclusion: the mayoral election affects referendum votes only by bringing electors to the
polling station; it changes neither whether regular voters vote nor how, nor whether their
ballots are valid; single-candidate races and the no-quorum benchmark are partial checks.
(iii) Monotonicity: nobody skips the referendum because of the mayoral election. (iv) Refusal:
the shortfall counts refusals only if referendum-only voting and the differences between the two
electorates (EU citizens may vote for mayor; Italians abroad vote in referendums by post) are
small; the 2020 rate of 0.2% is consistent with this but cannot rule out offsetting flows.

**M4. Would the referendums have passed? (about 130 words).** Three steps, from the fewest
assumptions to the most. (1) Where the mayoral election happened, bound the decliners' vote: all
NO, then all YES [R15], conditional on (iv). (2) Universal concurrency: a Bayesian multilevel model
predicts, for every municipality without a mayoral election, the extra voters, YES and NO votes
and decliners, from area × size, its own last mayoral turnout before 12 June 2022, its usual
referendum turnout (2011 and December 2016; not April 2016, the baseline of the effects, which
would add regression to the mean) and its province, with partial pooling across 84 provinces
[R22]; Gibbs sampler checked against Stan [R23, R24]; voters abroad unchanged; concurrency in
Sicily and Friuli-Venezia Giulia from official regional lists. (3) Full turnout: the breakdown
value.

**M5. Inference (about 40 words).** Every standard error and interval from one bootstrap (999
resamples of municipalities, percentile intervals), which also captures the estimated weights;
resampling whole provinces as a check.
Elector-weighted first, unweighted alongside.

### Results (640 words)

**R1. The mayoral election brought people out (about 80 words).** Referendum turnout rose by
**35.9 points** (s.e. 1.4; elector-weighted), 39.1 unweighted (`main_estimates.csv`). Fig. 1:
in the three referendums before 2022 the two groups differed in turnout by at most 0.3 points and
in YES share by at most 1.2 (0.5 unweighted); in the two after, by up to 1.4 and 2.5 points
(`event_study.csv`). Several joint tests reject equality, most clearly for the elector-weighted
YES share (`event_study_pretests.csv`): say so, then point to R4.

**R2. Compliers are less favourable to YES (about 170 words).** Table 1. Five questions pooled,
elector-weighted: compliers' valid ballots **56.4% YES**, regular voters' **70.4%**, gap
**−14.0 points** (s.e. 1.8; 95% interval −17.8 to −10.9); unweighted −10.7 (0.9). Counting blank
and invalid ballots, 44.7% of compliers' ballots were YES. Negative on every question, from −9.5
(Q1) to −17.2 (Q4); on Q1 and Q2 compliers' valid ballots were just under half YES (47.9% and
49.0%). One complier in five (21%) cast a blank or invalid ballot, against one in fourteen (7%)
in 2020. In September 2020, without a quorum: +7.0 (3.4; interval −1.5 to 11.8)
elector-weighted, +0.3 (1.4) unweighted, from −3.3 to +11.8 across the specifications with fixed
effects: no robust gap. Difference between the two gaps: −21.1 points (3.9) elector-weighted,
−11.0 (1.6) unweighted. (`main_estimates.csv`, `quorum_contrast.csv`, `robustness_2020.csv`)

**R3. One mayoral voter in seven does not take the ballot (about 140 words).** Fig. 2. In June
2022 the 753 concurrent ordinary-statute municipalities had 3.74 million mayoral voters and
**14.9%** fewer referendum voters; the shortfall was 16.3% in 2009 and 14.6% in 2025 (quorum),
**0.2%** in 2020 (no quorum) (`ballot_refusal.csv`). Of every 100 electors in 2022 concurrent
municipalities: 15 regular voters, 36 compliers, 9 decliners, 40 stayed home; in 2020: 53, 19,
0.2 and 27 (`decomposition.csv`). Compliers are thus about 42% of those who would otherwise have
abstained; the rest are unobserved. Not emigrants coming home to vote for mayor: 11.6% where
fewest electors live abroad (`ballot_refusal_by_electors_abroad.csv`). Smaller where the
centre-right, whose League promoted the questions, was stronger in 2018: −4.5 points per standard
deviation (`who_declines_2022.csv`, weighted by mayoral voters).

**R4. Robustness (about 130 words).** Ten other specifications: −10.2 to −15.4 points
(elector-weighted; unweighted −9.1 to −11.3, and −19.1 without fixed effects;
`robustness_2022.csv`). Province resampling: s.e. still 1.8. Sensitivity to pre-existing
differences (`sensitivity_pretests.csv`): subtracting the differences of each earlier referendum
leaves the elector-weighted gap between −10.4 and −20.5; those of March 2026 shrink it to −1.7,
and the least favourable combination to −0.8; unweighted it stays at −6.3 or below. **Write this
honestly: it is a conditional check, not a guarantee.** Negative in all seventeen groups (−4.2 to
−20.2), including single-candidate races (−6.0, s.e. 2.6), where the local contest is weakest
(not "where no campaign could sway votes"). Other quorum referendums: 2025, −20.9 (3.3); 2009,
−7.7 and −12.1 (`other_quorum_referendums.csv`). Armillei and Cavallotti's 2020 cross-section
also shows a 1.0-point turnout difference in December 2016, before the 2020 elections; once each
municipality is compared with itself their small YES effect shrinks to about zero and the implied
gap is close to ours (`replication_ac_placebo.csv`, `replication_ac_bridge.csv`). No scare quotes.

**R5. Would the referendums have passed? (about 170 words).** Fig. 3.
*Where the mayoral election happened* (744 municipalities, official totals): turnout 51.2%,
60.0% counting the decliners; YES won all five among valid votes (51.0% to 68.9%). Counting every
decliner as NO, Q1 and Q2 lose (42.5% and 43.6%), Q3 to Q5 still win (54.8% to 57.1%)
(`h4_bounds_concurrent.csv`).
*Universal concurrency* (model-based scenario): median turnout 49.3% (Q1; 95% credible interval
48.5 to 50.0); posterior probability of the quorum 0.02 to 0.04 by question; YES wins all five
among valid votes (probability above 0.99: a rounded simulation share, not certainty). With the
missing ballots cast: 57.7%, and Q3 to Q5 pass even if every decliner votes NO. Median turnout
below 50% in every check (45.6 to 49.7%), including caps on large cities, a version without the
model, the model without province effects or with April 2016 turnout as predictor (highest
probability of the quorum, 0.20), and own mayoral turnout adjusted for its election day
(48.8%: many municipalities last elected their mayor together with the 2019 European vote or
the 2020 referendum) (`h4_universal_concurrency.csv`). Say "median", and say that the intervals
cross 50% in some checks.
*Full turnout:* YES would lose Q3 to Q5 only if those who stayed home were less than 43.1% to 43.7%
favourable, far below the compliers' 60.5% to 63.5%; Q1 and Q2 are toss-ups (`h4_full_turnout.csv`). This
describes an assumption, not an estimate of how never-voters would vote.

### Discussion (230 words)

**D1. The answer.** Abstainers are not of one kind. Those a local election brings out are less
favourable to YES and often uncommitted (one in five blank or invalid, which can mean
indifference, confusion or protest), yet their valid ballots favoured three questions and split
about evenly on two. Others came and did not take the ballot, almost only when a quorum made
abstention count: consistent with deliberate abstention, but aggregate totals cannot show motives
or preferences. We identify the preferences of the abstainers a local election mobilizes (about
four in ten of those who would stay home), not of all abstainers.

**D2. The consequence.** In the actual vote, with 20.5% turnout, the quorum was out of reach
whatever the decliners did. In the universal-concurrency scenario, refusing the ballot would have
kept turnout below the quorum, whereas voting NO would have let three questions pass: the no-show
paradox [R17, R18]. The field data show behaviour consistent with the incentives; the scenario
shows how it could become decisive. Do not write "observed in the field".

**D3. Implications.** Holding referendums with local elections everywhere would probably have
raised turnout to just below the quorum, not above it. An approval quorum (a minimum share of all
electors voting YES) discourages turnout less than a participation quorum in the laboratory
[R20]. Field evidence on quorum-related abstention, so far documented mostly in theory,
cross-national data and the laboratory.

### Validity (250 words)

All four types [R25]: the threat, what we did, what remains. About 60 words each.

- **Statistical conclusion validity.** Nearby municipalities are not independent (resampling
  whole provinces leaves the standard error of the gap unchanged); the main quantities are ratios
  (bootstrap); five questions (pooled as the planned primary summary; all five reported). With
  6,496 municipalities small pre-existing differences are detectable: several pretests reject;
  differences of the size seen before 2022 leave the gap clearly negative, while those of March
  2026 nearly remove the elector-weighted gap, though not the unweighted one.
- **Internal validity.** The election calendar is not random (larger, more southern
  municipalities). First differences, province fixed effects, the event study (close, though not
  identical, changes outside 2022). The five-year cycle alone as instrument (voted in June 2017)
  avoids early dissolutions but still assumes that the 2017 cycle is unrelated to changes in
  referendum voting; it gives a similar gap (−12.9 elector-weighted; `robustness_2022.csv`).
  Mayoral campaigns could sway regular voters: the gap remains in single-candidate races, though
  even these can involve campaigning.
- **Construct validity.** Compliers are those who vote when voting costs nothing. A blank ballot
  does not uniquely measure indifference. Decliners are a net shortfall between two official
  totals for slightly different electorates: we observe that fewer people took the ballot, not
  who refused it or why: "deliberate", not "strategic".
- **External validity.** Concurrent municipalities are not a random sample; our estimates
  describe their electors. Universal concurrency extrapolates to large cities (capped in a check)
  and to municipalities whose last mayoral election coincided with another vote (adjusted in a
  check), and assumes campaigns and boycott calls would not change if every municipality voted.
  One country, but the shortfall under a quorum recurs in 2009 and 2025, and participation
  quorums exist elsewhere [R19].

### Limitations (105 words)

- Aggregate counts identify the shares of groups, not individual motives; the shortfall nets out
  people who voted only in the referendum.
- The decliners' votes are never observed: bounds, not a point estimate.
- Universal concurrency is a model-based scenario; its probabilities are conditional on the model.
- The elector-weighted gap leans on large municipalities, whose YES share differed by up to one
  point before 2022.
- The 2020 benchmark differs from 2022 in subject, salience, the pandemic and concurrent regional
  elections, not only in the quorum: the contrast is suggestive, not a causal effect of the quorum.

### Conclusion (80 words)

The answer to the title, for those a local election brings out: less favourable to YES than
regular voters, but not rejecting the proposals. Referendum voters fall short of mayoral voters
when, and almost only when, abstention counts, and under a turnout quorum not taking the ballot
could decide the outcome; what surveys on why
people refuse the ballot, and other countries with quorums, could add.

### Data, code and use of AI (75 words)

All data are public. Code, data and instructions to reproduce every number:
https://github.com/nicolaaldieri/Referendum-IV. State every AI tool used substantively and what
for: Claude Code (Anthropic; Claude Opus 5.5) for writing and debugging code, locating and
checking data sources, drafting and editing text; ChatGPT (OpenAI; 6.1-Sol, Ultra) for an
independent review of the draft. Claim only checks we actually did: tables are generated from the
code output, numbers in the text were checked against it, references and factual claims against
their sources. **To be agreed by the group, and true when we submit.**

---

## Figures and table

All four are two columns wide.

| | Content | File | Caption, in short |
|---|---|---|---|
| Fig. 1 | Event study, 2011–2026 | `output/figures/fig1_event_study.pdf` | Outside June 2022, concurrent and other municipalities differed little; turnout jumps only in June 2022 |
| Table 1 | Compliers and regular voters, 2022 and 2020 | `main_estimates.csv`, `quorum_contrast.csv` | Complier share, YES shares of compliers' and regular voters' valid ballots, gap with standard error and 95% interval, YES share of all compliers' ballots, blank or invalid ballots, first-stage F; elector-weighted and unweighted |
| Fig. 2 | Ballot refusal in four referendums; the four groups of electors | `output/figures/fig2_ballot_refusal.pdf` | Under a quorum, referendum voters fall about one in seven short of local-election voters (2009, 2022, 2025), 0.2% without (2020) |
| Fig. 3 | Would the referendums have passed? | `output/figures/fig3_outcome.pdf` | Universal concurrency: median turnout just below the quorum (labels give the posterior probability that turnout exceeds 50%, conditional on the model); with the missing ballots cast, three questions pass even if every decliner votes NO |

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
   turnout, the order and size of the prediction constraints (`h4_bounds_concurrent.csv`,
   `h4_universal_concurrency.csv`, `h4_full_turnout.csv`, `bayes_diagnostics.csv`)
9. The Bayesian model: specification, priors, convergence, Stan check, prior check, coefficients,
   the versions of the model (why not April 2016 turnout: regression to the mean; the election day
   behind each municipality's mayoral turnout, `bayes_last_mayoral_dates.csv`) (`bayes_*.csv`)
10. Concurrency in Sicily and Friuli-Venezia Giulia: the official regional lists, against the
    earlier turnout-jump rule (`h4_special_statute.csv`) [R26, R27]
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
| R7 | Armillei, F., Cavallotti, E. (2021). Concurrent elections and voting behaviour: evidence from an Italian referendum. BAFFI CAREFIN Working Paper No. 164 (August 2021), Bocconi University | The 2020 referendum; replicated | Original PDF (cover: N. 164) | ☐ |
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
| R26 | Regione Autonoma Friuli Venezia Giulia (2022). *Comuni elezioni 2022* (list of the 33 municipalities called to vote), autonomielocali.regione.fvg.it; decree n. 1050/AAL of 5 April 2022 | SI only: official list, FVG (saved in `data/raw/municipal/special_statute_20220612/`) | Original PDF read (23 Nov) | ☐ |
| R27 | Regione Siciliana (2022). Press releases of 1 April ("120 Comuni al voto il 12 giugno", with the list) and 10 June 2022, regione.sicilia.it | SI only: official list, Sicily (saved as above) | Pages read (23 Nov) | ☐ |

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
4. We give the course and group in a note on page 1, and the footer shows "PNAS — date — page".
   Is that fine?
5. After an independent review we changed the weighting of the estimates (every quantity now
   describes the electors of the concurrent municipalities) and toned down several claims. Is
   anything else in the design a concern?

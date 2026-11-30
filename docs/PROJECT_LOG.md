# Project log

A plain-language record of what we did, in order, and why. It is meant for the
whole group: read it top to bottom to follow the project from the first data file
to the current state, for example before the presentation.

- New entries go at the bottom. Add one whenever a pull request is merged.
- The design itself is in the [README](../README.md).
- What each variable means is in `data/processed/panel_codebook.csv`.
- Each step records the numbers as they were at the time. Step 10 (23 November)
  revised the estimates; for current numbers use the final report
  (`paper/report/main.pdf`) and the README.
- Some files mentioned below are no longer in the repository: the
  proposal-stage package (`preliminary analysis/`), the report outline
  (`paper/outline.md`), the group's section drafts (`collaborators/`) and the
  slides of the 19 November briefing. They were removed before the repository
  went public (Step 17) and are kept in the tag
  [`preliminary-analysis`](https://github.com/nicolaaldieri/Referendum-IV/tree/preliminary-analysis).

---

## Step 0. Before this repository (to 10 November 2026)

- **What we did.** We chose the topic on 8 November after a feasibility analysis,
  and wrote the abstract due on 10 November.
- **Where to look.** `preliminary analysis/` holds the feasibility package: a
  first version of the data, the estimates and a long report. It is frozen. We
  reuse its code, but all new work goes in `scripts/`.

## Step 1. Repository and README (14 November, pull request #1)

- **What we did.** Set up the GitHub repository, a `.gitignore` and the README.
- **Why.** Five people work on the same files. The README says what the project
  is, where things are and how we work (one branch and one pull request per piece
  of work).

## Step 2. Collecting the raw data (14–15 November, pull request #2)

- **What we did.** Downloaded every source the project needs into `data/raw/`.
  - *Ministry of the Interior (Eligendo):* eight referendums from 2009 to 2026;
    municipal elections of 2009 and 2012–2025; provincial elections of 2009;
    regional elections of 2020; European elections of 2019; Chamber 2018.
  - *ISTAT:* population by age, education, altitude, area and boundaries.
  - *Ministry of Economy and Finance:* taxable income.
- **How it is stored.** Files are kept exactly as downloaded. Large text files
  are zipped, and each ZIP was checked byte for byte against the original.
- **A gap we filled ourselves.** The Ministry's 2020 file leaves out the
  special-statute regions. We built the list of the 346 municipalities there that
  voted on referendum day from official regional documents
  (`scripts/00_special_statute_2020.py`).
- **What we learnt.**
  - The Ministry's files identify municipalities by name, with no code.
  - For 2025 and 2026 the municipality-level files must be used: the
    polling-station file for 2026 is missing 21 municipalities.
  - Marche is missing from the Ministry's 2020 regional-election file.
  - We count 952 municipalities voting for mayor on referendum day in 2020; the
    closest paper (Armillei & Cavallotti 2021) reports 962. Still to reconcile.

## Step 3. Agreeing the design (15 November)

- **What we did.** Before writing any analysis code, we went through the main
  design choices one by one, with the alternatives and their costs.
- **A finding that changed the framing.** In a municipality voting for mayor on
  referendum day, a voter can take the mayoral ballot and decline the referendum
  ballot; a declined ballot does not count toward the quorum. Comparing the two
  voter counts in the same municipalities:

  | Referendum | Quorum? | Local voters who declined the referendum ballot |
  |---|---|---|
  | June 2009 | yes | 17.2% |
  | June 2022 | yes | 14.8% |
  | June 2025 | yes | 14.6% |
  | September 2020 | no | 0.2% |

  (First-question counts; Step 5 gives the final figures, averaged over each
  referendum's questions.) These people were at the polling station and still
  abstained. So abstainers
  come in two kinds, and our data can separate them: *compliers* vote once they
  are there (passive abstainers), *decliners* refuse (deliberate abstainers).
- **What we chose, and why.**

  | Choice | Alternatives we set aside | Why |
  |---|---|---|
  | Headline: "Who abstains under a quorum: the indifferent or the opposed?" | "The quorum causes strategic abstention"; "Would the referendums have passed?" | Every part of this question is answered by our data. The first alternative rests on comparing referendums that differ in topic; the second needs an assumption about people we never observe. Both stay in the paper as supporting evidence and as bounds. |
  | Main model: each municipality compared with itself in an earlier referendum (first difference), with province fixed effects | One model over all referendums; a single-year comparison with controls | Simple to explain, and it gives the complier shares directly. The other referendums are used to test for pre-existing differences. |
  | Ballot refusal as the second main result | Supplement only | It is our most direct evidence of deliberate abstention. |
  | Results shown unweighted and weighted by electors; weighted is the headline | Unweighted only | The question is about voters, not about the average municipality. The 2020 result depends on the weighting, so both must be shown. |
  | Bayesian model for one job: the probability that YES would have won | Bayesian as the main estimator | It adds a probability statement that the standard estimates cannot give, without costing many words. |
  | Main text on 2022 and 2020; 2009 and 2025 in the supplement, except ballot refusal | All four in full | In 2009 and 2025 the local elections were runoffs, which only happen in larger towns after a close first round: a weaker comparison. |

- **Literature check.** A web search found no study that measures ballot refusal
  at concurrent elections. We will say "to our knowledge".
- **Where to look.** README sections *Research question and hypotheses* and
  *Research design*, including the table of the four validity types.

## Step 4. Building the panel (15 November, pull request #3)

- **What we did.** Wrote `scripts/02_build_panel.R`, which turns the raw files
  into one table: one row per municipality, referendum and question, from 2009 to
  2026, with the result, whether a local election fell on the same day, and the
  municipality's characteristics. Output: `data/processed/panel.csv.gz`.
- **Problems met and how we solved them.**
  - *No codes, only names.* Names are reduced to capital letters and matched to
    the municipality list of June 2022; ISTAT codes are then attached (7,901 of
    7,903 municipalities).
  - *The same place under different names.* Renamed municipalities (Negrar to
    Negrar di Valpolicella) are linked through their ISTAT code. Bilingual names
    and names that lost accented letters in the Ministry's files are matched with
    two extra, stricter rules, and each such match is logged.
  - *Mergers.* A merged municipality is not the same unit as before. A link
    through the code is accepted only if the electorate barely changes, which
    rejects mergers.
- **Checks passed** (all in `output/tables/data_verification.csv`).
  - Vote counts identical to the preliminary panel on every shared row.
  - 753 municipalities with a mayoral election on referendum day in 2022 and 606
    in 2020, as before.
  - No duplicate rows. Every covariate present for every municipality of the main
    sample.
  - Running the script twice gives identical files.
- **The main sample.** 6,496 ordinary-statute municipalities present in all six
  referendums from 2016 to 2026; 744 of them voted for mayor on referendum day in
  2022, and 604 in 2020.

## Step 5. The main results (16 November, pull request #4)

- **What we did.** Estimated the paper's main results on the panel.
  - `scripts/helpers/estimation.R` holds the estimation tools, explained in plain
    words at the top of the file.
  - `scripts/03_descriptives.R` checks that the comparison is fair.
  - `scripts/04_main.R` produces the results.
- **First, a check.** The estimation code was moved from the preliminary folder.
  On the same 6,481 municipalities, the new code returns the preliminary
  estimates exactly (`scripts/checks/check_against_preliminary.R`).
- **How the estimate works, in one paragraph.** For each municipality we take
  the change in turnout and in YES and NO votes between a referendum and an
  earlier one in which nobody had a local election. We then compare that change
  between municipalities that voted for mayor on referendum day and the others
  in the same province. The extra turnout is the share of compliers. The extra
  YES and NO votes say how they voted. What is left belongs to the regular voters.
- **What we found.**
  - *Turnout (H1).* A mayoral election on referendum day raised 2022 turnout by
    37 points (counting every elector the same). In the three earlier
    referendums the same municipalities differ from the others by at most 0.5
    points; in the two later ones by at most 1.1 points on turnout and 1.3 on the
    YES share (Figure 1).
  - *How compliers vote (H3).* In June 2022, 57.5% of compliers voted YES against
    68.8% of regular voters: a gap of −11.3 points (95% interval −13.6 to −7.7).
    In September 2020, with no quorum, there is no negative gap: +7.4 points
    weighted (interval −0.7 to +11.8), +0.1 unweighted.
  - *Ballot refusal (H2).* Of the people who voted in the local election, 16.3%
    (2009), 14.9% (2022) and 14.6% (2025) declined the referendum ballot when a
    quorum applied, and 0.2% in 2020 when it did not (Figure 2).
  - *Who is who.* In June 2022, of every 100 electors where a mayor was being
    elected: 14 regular voters, 37 compliers, 9 decliners, 40 did not come.
- **What we must be honest about.**
  - The two groups are very similar before 2022, but not identical: differences
    of up to 0.5 points are sometimes statistically detectable because the sample
    is large. Stage 3 will measure how much they could move the gap.
  - The 2020 result depends on the weighting. The safe statement is "no negative
    gap in 2020".
  - On two of the five 2022 questions compliers split about evenly.
  - Ballot refusal shows that people abstain on purpose. It does not show why:
    opposition and lack of interest look the same in these counts.
- **Where to look.** README section *Results so far*; tables in `output/tables/`;
  figures in `output/figures/`.

## Step 6. Does it hold up? Robustness and replication (16 November, pull request #6)

- **What we did.** Tried to break the main result, and replicated the closest
  paper. Two scripts: `scripts/05_robustness.R` and `scripts/05b_replication_ac.R`.
- **Why.** A result that depends on one particular choice is not a result. And a
  published paper on the same 2020 referendum reports numbers that seemed to
  contradict ours.
- **What we tried on the 2022 gap, and what happened.**
  - *Other reasonable choices* (another baseline referendum, other fixed
    effects, standard errors clustered by province, only municipalities on their
    regular five-year calendar, the calendar alone as instrument, no mergers,
    small towns only, Sardinia added): the gap stays between −7.6 and −12.3
    points.
  - *Pre-existing differences.* In referendums with no mayoral election the
    2022 group differs from the others by up to about one point. If the largest
    such difference were hiding in June 2022, in the least favourable direction,
    the gap would shrink to −3.5 points (weighted). It would not disappear.
  - *Groups of municipalities.* The gap is negative in all seventeen groups we
    looked at (by size, area, party strength, education, type of mayoral race).
  - *Is it the mayoral campaign?* In the 97 towns with a single mayoral
    candidate there is no local campaign that could change referendum votes. The
    gap is still there: −6 points.
  - *Other quorum referendums.* The same gap appears in June 2025 (−21 points,
    13 runoffs) and June 2009 (−8 to −12 points, mayoral and provincial runoffs).
- **What we learnt about 2020.** Without a quorum there is no robust gap: the
  estimate moves between −3.5 and +13 points depending on the baseline
  referendum, the sample and the weighting. We now say "no robust gap in 2020", not "no gap".
- **The closest paper (Armillei & Cavallotti 2021).**
  - We reproduce their main table closely on our data (turnout +24.5 against
    their +24.25; YES share −0.8 against their −0.96).
  - Their regression compares municipalities within 2020 only. Run on the
    results of December 2016, it "finds" that the 2020 mayoral election changed a
    vote held four years earlier. So it picks up differences that were already
    there.
  - Once each municipality is compared with itself, their effect on the YES
    share shrinks to about zero, which is our estimate. The two papers do not
    contradict each other; ours removes a source of bias.
  - We decided not to replicate their second design (regional elections,
    comparison across regional borders): it is a different treatment from ours,
    and the paper will say so.
- **What we learnt about ballot refusal.**
  - It is not emigrants coming home to vote for mayor: where almost no elector
    lives abroad, 11.6% of local voters still declined in 2022.
  - It is lower where the centre-right, which sponsored the 2022 questions, is
    stronger. That fits "the opposed decline", but it is a pattern across
    municipalities, not proof about individuals.
- **An oddity we found.** In Castelguidone one person voted in the 2022 mayoral
  election (a single outside list, boycotted) while 21 voted in the referendum.
- **Where to look.** README section *Results so far*, points 4 to 8; figures
  `figS_robustness` and `figS_heterogeneity`.

## Step 7. Would the referendums have passed? Bounds, Bayesian model, outline (17 November, pull request #7)

- **What we did.** Answered the fourth hypothesis in `scripts/06_bounds_bayes.R`,
  and wrote the plan of the report, section by section, in `paper/outline.md`.
- **Why.** Steps 5 and 6 say who abstains. This step asks whether it mattered:
  would the five June 2022 referendums have passed if more people had come to
  the polling station?
- **Three steps, from the fewest assumptions to the most.**
  - *Where a mayor was elected* (744 municipalities), nothing needs estimating:
    we see the referendum votes and the decliners. Referendum turnout there was
    51.2%, above 50%, and YES won all five questions. Only the decliners'
    vote is unknown, so we counted them all as NO, then all as YES: Q1 and Q2
    lose if they all vote NO, Q3 to Q5 win anyway.
  - *A mayoral election everywhere* ("universal concurrency"): a model predicts,
    for every other municipality, the extra voters, YES and NO votes and decliners.
    Turnout would have stopped at 49.3%: the probability of reaching the quorum
    is 0.02 to 0.04. With the decliners voting, 57.7%, and Q3 to Q5 would pass
    even if every decliner voted NO.
  - *Full turnout:* YES would lose Q3 to Q5 only if the people who stayed home
    were less than 43% to 44% YES; the compliers were 61% to 64%. Q1 and Q2 are
    toss-ups.
- **What it means.** With a mayoral election everywhere, the people who refuse
  the ballot on purpose would have decided the outcome: by staying out they keep
  turnout below the quorum, and three questions fail that would have passed had
  they voted against them. Theory calls this the "no-show paradox".
- **Why the model changed from the preliminary one.** The preliminary model
  pooled whole provinces. But a mayoral election brings out fewer extra voters in
  the large cities of the North and Centre, where people vote less for mayor:
  Rome would have received the effect of the small towns around it. The new
  model learns from municipalities and predicts municipalities. It uses the
  municipality's area and size, its own last mayoral turnout and its habitual
  referendum turnout (2011 and December 2016), and lets provinces with few
  concurrent municipalities borrow strength from the others. These predictors
  explain 45% of the differences in the effect between municipalities, against
  39% with area and size alone.
- **Why pool across provinces, when some have only one or two concurrent
  municipalities?** The groups are the 84 provinces, not the municipalities.
  Partial pooling is designed for small groups: a province with one concurrent
  municipality leans mostly on the national prediction, one with thirty mostly
  on its own data. How much provinces differ is estimated from all 84, and a
  tighter or looser prior gives the same national results.
- **Why referendum turnout is measured in 2011 and December 2016 (decided 17
  November).** The first version used April 2016 turnout. A check without the
  province effects moved the forecast more than expected, and the reason was
  this predictor: April 2016 is also the starting point of the effects, so a
  municipality with an unusually high turnout that day shows a smaller change
  for that reason alone. This is regression to the mean. Its slope doubled when
  municipalities were compared within their province (−0.99, against −0.51
  without province effects). With the 2011 and December 2016 average, which the
  effects do not use, the slope is −0.67 with province effects and −0.63
  without, and the province effects no longer change the answer. The forecast
  barely moves: 49.3% now, 49.4% with April 2016 (49.7% with April 2016 and no
  province effects, the version that revealed the problem).
- **How we checked it.**
  - Four independent chains of the Gibbs sampler agree (R-hat at most 1.01).
  - The same model written in Stan, a different algorithm, gives the same
    answers: national turnout 49.3% and the same YES shares.
  - A tighter or looser prior changes nothing.
  - A simple version without the model (average effects by area and size) gives
    49.0%; capping large cities at their own mayoral turnout, 48.5%; leaving the
    special-statute regions as they were, 45.6%; the same model without province
    effects, 49.4%; the earlier version with April 2016 turnout, 49.4%. Turnout
    stays below the quorum in every version.
- **A gap in the data, filled.** The Ministry's files do not cover Sicily and
  Friuli-Venezia Giulia, which run their own municipal elections. We identified
  the municipalities that voted for mayor there by their turnout jump against
  April 2016. Where we know the answer the rule is right for 98.5% of
  municipalities; it finds 119 in Sicily and 33 in Friuli-Venezia Giulia, against
  120 and 33 in the official counts.
- **Decisions on the paper (17 November).** The title stays "The Silent
  Majority?". The report uses the official PNAS template. Sections: abstract,
  keywords, introduction (with the institutional background and policy
  relevance), literature review, data, methodology, results, discussion,
  validity, limitations, conclusion. The outline gives each section its length,
  content, numbers and references, so that everyone can draft from it.
- **What we must be honest about.** Universal concurrency is a scenario built
  with a model, not something we observe. It assumes that municipalities without
  a mayoral election would have reacted like similar ones that had one. The
  decliners' vote is never observed, which is why we report bounds.
- **Where to look.** README section *Results so far*, point 9; Figure 3
  (`output/figures/fig3_outcome.png`); `paper/outline.md`.

## Step 8. The plan of the report, checked sources, data access (18 November, pull request #8)

- **What we did.** Prepared everything the report needs, so that it can be
  written from `paper/outline.md`:
  - *The outline*, rewritten as the full plan of the report: what each section
    says, its word budget (2,920 words in all), every number with the file that
    produces it, and how to set up the official PNAS template.
  - *References*, all 27 checked on 18 November against the publisher's record
    (through the DOI) or the original document, and their abstracts read to
    confirm what we cite them for. Each still has a box for one of us to tick
    after opening it: the course asks us to verify AI-found references ourselves.
  - *Facts*, checked against official or reliable sources. Three were open:
    - a refused ballot is not counted toward the quorum: the Ministry of the
      Interior's own instructions for 12 June 2022 (Circular 62/2022, section G)
      say so, separately for each vote held that day;
    - 120 municipalities voted for mayor in Sicily and 33 in Friuli-Venezia
      Giulia on 12 June 2022 (the regional decree calling the Friuli-Venezia
      Giulia elections; the list of Sicilian municipalities that voted);
    - the 2022 questions were promoted by the League and the Radicals.
    Three references in the README that had never been checked were removed.
  - *Data access* (the guidelines ask for "code and data, or access
    instructions"): `data/raw/MANIFEST.csv` lists all 87 raw files with the
    publisher, the official page, how we stored them and a fingerprint (SHA-256
    checksum). `scripts/01_check_raw_data.R` recomputes the fingerprints: all 87
    files are exactly as downloaded.
  - *Figure 3*: the probability labels no longer cross the quorum line. The
    script was rerun; every result table came out byte-identical, so no number
    changed.
- **Decisions (18 November).** No Significance box (the course does not ask for
  one, and it would cost about 100 words); the report looks like the course's
  PNAS-format reports of past years (orange title and headings, Helvetica, two
  equal columns from the first page, no logo), and the introduction has no
  heading, as PNAS asks; the slides come in a later step.
- **Where to look.** `paper/outline.md` (start from *The argument on one page*);
  `data/raw/MANIFEST.csv`; README sections *Data* and *How to reproduce*.

## Step 9. Group meeting: who writes what (19 November, pull request #9)

- **What we did.** Went through the whole project together, from the question to
  the validity of the design, using the slides now in
  `presentation/briefing_slides.pdf` (87 slides; every number comes from
  `output/tables/`, and each slide names its source file).
- **Decisions.** The same split for writing the report and for the final
  presentation, in speaking order: Georgina, introduction and literature review;
  Tommaso, data; Nicola, empirical setting, methodology and results; Pietro,
  validity (threats and strengths); Tommaso, limitations; Francesco, discussion and
  conclusion. Each of us drafts their part from `paper/outline.md`; Nicola joins
  the parts, writes the abstract and the AI statement, and formats the report;
  Georgina proofreads it. Once the report is complete, we prepare the final slides.
- **Outline.** The table of sections shows who writes each one. The compliers' YES
  share is to be written as the second stage of two-stage least squares (change in
  YES votes on the change in valid votes, instrumented by the mayoral election), so
  that it is clear where the instrument is used.
- **Where to look.** README section *Team*; `paper/outline.md`, *Format and length*;
  `presentation/briefing_slides.pdf`.

---

## Step 10. Revisions after an independent review (23 November)

- **Why.** An independent review of the draft report and supplement (produced
  with ChatGPT; it had the PDFs, not the code) raised 26 points. We checked each
  one against the code and the data before changing anything: most were right,
  one was mistaken (the mayoral-turnout predictor never uses the same-day 2022
  election), and checking it revealed a related problem the review had missed.
- **Who the estimates describe.** The regular voters' YES share subtracts the
  compliers' votes from the observed votes of concurrent municipalities. The
  compliers' votes came from province-fixed-effect regressions, which weight
  provinces by how evenly they mix concurrent and other municipalities, while the
  observed votes counted every concurrent municipality. The two parts described
  slightly different populations. Now, in each province, the other municipalities
  are reweighted to the electorate of the concurrent ones (`att_w()` in
  `helpers/estimation.R`), so every quantity describes the electors of the
  concurrent municipalities (the effect on the treated). The event study, the
  balance table, the quorum contrast and the sensitivity analysis use the same
  weights. Results: 2022 gap −14.0 (s.e. 1.8) elector-weighted, −10.7 (0.9)
  unweighted; turnout effect 35.9 and 39.1; 2020 gap +7.0 and +0.3. The
  elector-weighted gap is now the less robust one: the differences seen in March
  2026 would shrink it to −1.7 (worst combination −0.8), while the unweighted gap
  stays at −6.3 or below.
- **What the refusal count is.** Mayoral voters minus referendum voters is a net
  shortfall between two official totals, not a count of individual refusals. It
  is negative in 3 of 753 municipalities in 2022 and in 149 of 606 in 2020. We now
  say so, report the negative cases, and present the bounds as conditional on
  reading the shortfall as refusals.
- **Sicily and Friuli-Venezia Giulia.** Their concurrent municipalities now come
  from the official regional lists (`scripts/00b_special_statute_2022.py`; sources
  in `data/raw/municipal/special_statute_20220612/`, added to the manifest). The
  old turnout-jump rule had missed one Sicilian municipality and flagged one in
  Valle d'Aosta (which voted on 15 May); the forecast is unchanged.
- **The election day behind the predictor.** Most concurrent municipalities last
  elected their mayor on 11 June 2017, alone; most others did so together with the
  European elections of 2019 or the referendum of 2020, which raised turnout by
  6.9 and 5.3 points for comparable municipalities. A new check removes
  these day effects: median national turnout 48.8% instead of 49.3%.
- **Wording.** Claims limited to what is identified (the abstainers a local
  election mobilizes, about 42% of those who would stay home); "no-show paradox"
  presented as a scenario, not a field observation; medians and model-conditional
  probabilities; the 2020 contrast as suggestive; single-candidate races as a
  partial check; the runoff rule stated correctly; the pooled outcome described as
  our planned primary summary, not preregistered; Q3 called "separation of
  functions" (the official title); Armillei & Cavallotti as Working Paper No. 164.
- **Consistency.** The robustness tables read the main rows from `04_main.R`, so
  every document shows one bootstrap; the prediction constraints, their order and
  how often they bind are documented; failed bootstrap draws are counted (none).
- **Checks.** Every raw file matches the manifest; the old formula still
  reproduces the preliminary analysis exactly; a rebuild of every script from a
  fresh copy of the repository gives byte-identical processed data, tables and
  figures (52 files).
- **Where to look.** README, *Results so far*; `paper/outline.md` (updated numbers
  and wording); `output/tables/`.

## Step 11. Second review: internal inconsistencies (23 November)

The reviewer read the revised draft and found errors and contradictions, which
we checked against the code before changing anything. This step fixes only
those; choices of model and method it raised are left for later.

- **Standard errors.** The regression standard errors of the turnout effect and
  of compliers' YES share treated the reweighting as fixed, although it is
  estimated from the sample; with elector weights they were too small (0.9 and
  0.8 points against 1.4 and 1.2 from the bootstrap). Every standard error of the
  main estimates now comes from the same bootstrap draws as the gap and its
  interval, which are unchanged. The regression ones are kept as `*_se_reg`.
- **A wrong count.** The table of election days behind the predictor grouped all
  971 municipalities that elected a mayor on 12 June 2022 as "model data", so
  the report said 762 of the 744 concurrent municipalities last voted in June
  2017. The table now separates the 744 used to fit the model from the other
  concurrent municipalities.
- **Labels.** The 2009 rows "municipal runoff only" and "provincial runoff only"
  overlap, so "only" is gone; the probability in Fig. 3 and the Stan table no
  longer prints as exactly 0 or 1; Fig. 2A is called the net shortfall.
- **Where the main text still overstated what the totals show.** It now speaks of
  the net shortfall throughout, gives deliberate refusal as one reading of it,
  and describes compliers by their vote pattern rather than as "lukewarm".
- **Smaller corrections.** Mayoral runoffs also follow a tie in municipalities
  below 15,000 inhabitants (Legislative Decree 267/2000, art. 71(6)); an
  unsupported sentence on the construction uncertainty is replaced by what the
  model can and cannot separate; the check against the preliminary analysis is
  described as a check of the panel and code; the samples of the 2022 and 2020
  comparisons are named.

---

## Step 12. The final report, after the TA meeting (24–25 November)

We met the TA on 24 November. He found the question interesting and asked for
more transparency and clearer exposition. The group's section drafts
(`collaborators/`) arrived the same day; they were written from the outline and
quote the numbers of 18–19 November, so they were merged by content and updated
to the current numbers (`collaborators/README.md` says how each was used). What
changed, point by point:

- **A bigger puzzle first.** The introduction now opens with falling turnout
  (European Parliament elections: 62% in 1979, 51% in 2024; Italy 86% to 48%)
  and the question of whether low turnout changes outcomes (Lijphart 1997;
  Citrin et al. 2003; Kostelka and Blais 2021, all checked), then narrows to
  quorum referendums, where abstaining is itself a vote, and to Italy. The
  abstract follows the clear structure of our first abstract, which the TA liked.
- **Transparency.** A table (Table 2) states each identifying assumption, how we
  check it and what remains open, and the validity section names the trade-off
  of studying one country (internal against external validity). The weakest
  point is said openly, now with a confidence interval: net of the March 2026
  differences the elector-weighted gap is −1.7 points (95% interval −10.5 to
  9.3), so its robustness to differences of that size is not established; the
  unweighted gap stays at −8.3 (−11.4 to −5.4).
- **OLS next to the IV.** The same regression without the instrument gives
  60.1% YES per extra valid vote against 56.4% by 2SLS (weighted). Among
  municipalities without a mayoral election, changes in YES and valid votes
  were about one-for-one (slope 1.03), consistent with supporter mobilization
  (an association, not an identified flow of voters; wording corrected in
  Step 13).
- **Different elections, different voters.** Compliers are the people a
  mayoral election brings out; another election could bring out others. In
  2009 provincial runoffs, a different election, gave a similar gap (−12.1).
  In the 2022 concurrent municipalities, mayoral turnout exceeded the 2019
  European turnout by 20 points in the South and fell 9 short in the North;
  where it out-draws the European election most, the gap is smaller (+0.5,
  s.e. 4.6, against −20.9). This is an exploratory municipal association that
  mirrors the North–South split (Step 13 narrows its reading).
- **Who the concurrent municipalities are, and how that fits the fixed
  effects.** A new SI figure shows every characteristic across Italy and within
  province: concurrent municipalities are larger and more southern, but within
  province they resemble the others. The design needs parallel changes, not
  equal levels; a robustness row holding size, density, altitude, income,
  education, age and 2018 party votes fixed lets trends differ by them: −10.8
  weighted, −10.2 unweighted.
- **Q1 and monotonicity.** Q1 (the Severino law) also suspends mayors after
  some convictions (Legislative Decree 235/2012, arts. 10–11, checked on
  Normattiva). The complier share and the shortfall are the same on all five
  questions (14.8% to 14.9%), so mayoral voters did not single it out, and the
  pooled gap without Q1 is larger (−15.1).
- **Clearer figures.** Figure 1 now shows two lines per panel (concurrent
  municipalities and the others of the same provinces) instead of event-study
  coefficients, which move to the SI; a new Figure 3 shows compliers and regular
  voters side by side in every referendum we can compare.
- **The Bayesian scenario, in proportion.** It keeps one figure (Figure 4) and
  about 90 words, presented as an implication of the main result under further
  assumptions, not a separate test.
- **Word count.** 2,975 words at the time (2,983 after Step 13, 2,998 after Step 14, 2,989 after Step 15), counting the abstract, every section and the
  words in Table 2 (a table made of words should count); captions, numeric
  tables, references and the SI do not.

Every number that existed before is unchanged: the new checks draw their
bootstrap samples from their own seeds, and the rows already in the output
files were compared byte by byte. The report and its SI are now in the
repository (`paper/report/`); the PNAS class stays local.

---

## Step 13. Final corrections and layout (25 November, evening)

A last independent review of the two PDFs raised seven points of
interpretation and presentation. We checked each against the code and outputs;
all seven were right, and two concerned sentences added the same day. No
estimate changed.

- **Scenario wording.** The national turnout of 49.3% and the checks (45.6% to
  49.7%) are posterior medians; some credible intervals cross 50% (one check
  gives a quorum probability of 0.20). The text and the Fig. 4 caption now say
  "median".
- **Figure 3 caption.** The grey bar spans the gap between two point
  estimates; it is not an interval. The caption now says so and points to the
  tables with the 95% intervals.
- **Mayoral against European turnout.** Kept as an exploratory association
  between municipalities: it uses the 2022 mayoral turnout itself, cannot show
  individual voting histories, and the larger complier share where mayoral
  turnout is high is partly mechanical. The two turnouts use different rolls.
  The mayoral roll includes all Italians registered abroad and EU citizens and
  is 9.7% larger than the referendum roll in these municipalities, which is why
  mayoral turnout is 54.7% on its own roll and 60.0% on the referendum roll
  (Fig. 2B); the 31 municipalities left out of the split change nothing (54.6%).
  The European rolls are also larger than the referendum ones (49.3 million
  against about 46.4 million nationally); if they hold fewer emigrants than the
  mayoral roll, the difference works against the split, not for it.
- **OLS.** The slope of 1.03 is now described as changes in YES and valid votes
  moving about one-for-one, consistent with supporter mobilization, not as extra
  votes going "entirely to YES". The SI table labels OLS columns as slopes.
- **Valid ballots and pooling.** Compliers' "mostly YES" refers to their valid
  ballots pooled over the five questions (44.7% of all their ballots; under half
  on Q1 and Q2). The abstract and conclusion say so, and the decisive weight of
  refusal is placed in the scenario, conditional on reading the shortfall as
  refused ballots.
- **Q1.** The SI no longer infers the sign of a direct mayoral effect from Q1
  having the smallest gap; it keeps the result without Q1 and says that equal
  shortfalls show no net difference in participation across questions.
- **Other-year concurrency.** "Six referendums without mayoral elections" is
  now "the six other referendums, when almost none of these municipalities
  elected a mayor"; the Fig. 1 caption says the concurrent line keeps the 4 that
  also voted in September 2020 and the 4 in June 2025 (the event study controls
  for own concurrency in every municipality, as before).
- **Layout.** Figures and Table 2 are one column wide, each right after the
  paragraph that discusses it; Table 1 runs across the top of page 2; captions
  start at the left margin. The column-width figures are drawn by
  `07_figures.R` (`fig*_col`). 5 pages, 2,983 counted words.

## Step 14. The group's comments on the final report (26 November)

The group read the merged report; we adopted these changes and left the rest
as it was. No estimate changed.

- **Percentage points.** Written out at first use in the abstract and in the
  main text; "points" afterwards.
- **OLS.** The Methods introduce it as a descriptive benchmark, not a causal
  estimate.
- **Monotonicity.** Internal validity now discusses it: it cannot be tested
  for individuals, but in 2020 almost no mayoral voter skipped the referendum,
  under a quorum refusing the ballot counts like staying home (so those who
  refused would likely have abstained anyway), and the shortfall was the same
  on every question.
- **Why Italy.** The abstract and the third paragraph of the introduction say
  why Italy is the test case (quorums often void referendums; official results
  for every municipality; a calendar set years in advance) before the findings;
  the "one country" caveat stays in External validity.
- **Cuts to stay within 3,000 words.** The approval-quorum aside in the
  Discussion, a sentence of the "Different elections" results that External
  validity repeats, and a redundant clause on the shortfall across questions.
  5 pages, 2,998 counted words.
- **Not changed.** Sample sizes stay explained in the SI (section S1); "(iv)"
  in Table 2 is the fourth assumption, not an abbreviation of instrumental
  variables; the US Senate comparison in the Discussion stays as written.

## Step 15. Proofreading (27 November)

Georgina Smiles proofread the report line by line
(`collaborators/Proofreading_Smiles.pdf`). We adopted the edits that clarify
the text at no cost in words: punctuation; "ones" made explicit as
municipalities; "tracked" for "ran with"; the Severino clause without a double
"on"; the monotonicity definition in parentheses; "gains" for "buys"; "Voters a
local election brought out"; and shorter phrasings (fixed characteristics of
municipalities, the rest remain unobserved, no sentence-initial "And"). We kept
the text where an edit would change its meaning (compliers are brought out by
the mayoral election, not the referendum; 2020 differed in the pandemic; the
quorum contrast "almost only when"), rename defined terms ("concurrent
municipalities", "regular voters", "baseline"), break the present-tense
convention for what the paper does, or add words. The US Senate sentence stays
as written. No estimate changed. 5 pages, 2,989 counted words.

## Step 16. The final presentation and last edits (28 November)

**Slides** (`presentation/final/slides.pdf`). Twenty slides for 12 minutes, in
the order of the Team table, so every member speaks: the puzzle of falling
turnout and the quorum, the literature and our contribution (Georgina); data
and the calendar of eight referendums (Tommaso); the three groups, the design
threat by threat, the IV ratio in numbers, the main table with first stage,
reduced forms, 2SLS and OLS, the shortfall and one slide on the Bayesian
scenario (Nicola); assumptions, robustness and the four validity types
(Pietro); limitations (Tommaso); conclusion and further research (Francesco).
A 31-slide appendix answers the likely questions; buttons on the main slides
lead to it, and every appendix slide leads back. The slide figures are redrawn
at slide size by `make_slide_figures.R` and the tables written by
`make_slide_tables.R` from `output/tables/`: no number is re-estimated. New for
the slides only: European Parliament turnout from the Parliament's official
results site, and three references (listed in `presentation/final/README.md`).

**Speaker guide** (`presentation/final/speaker_guide.pdf`). For every slide, a
script of about 130 words a minute (11 minutes in all), the detail behind it
and the wording to keep exact; then the design in detail, 36 tough questions
with who answers first, the numbers to know and a glossary.

**Report.** A second round of Georgina's proofreading, chosen by Nicola
(clearer connectives and phrasings; a reworded further-research sentence).
"YES won each question, with 53.1% to 73.3%" makes clear the range is across
the five questions. The AI statement still says Claude drafted and edited text.
No estimate changed.

**Word count.** Instructors told us the abstract does not count toward the
3,000 words. `wordcount.sh` now leaves it out (and still shows it) and prints
the count by section and subsection. 5 pages, 2,811 counted words.

**Last additions (29 November).** With the abstract out of the count, about 190
words were free. We used them for three things the group asked for:
- **The Bayesian model**, in Methods: what it relates (four effects per elector
  to area and size, past mayoral and referendum turnout, and province), partial
  pooling across provinces, the assumption behind its predictions (comparable
  municipalities would respond alike), and how its draws carry uncertainty into
  the national scenario.
- **Validity**: the first stage is strong (robust $F$ of 1,729); internal
  validity names the two threats and the direction of each bias (campaigns
  that moved regular voters toward NO would inflate the gap; the gap is smaller,
  −6.0, in single-candidate races; a continuing divergence like that of March
  2026 would make part of the elector-weighted gap a trend, while the
  unweighted gap survives every correction). "Q1 also concerned mayors": the
  Severino law covers every elected office, but its suspension rule hits
  mayors.
- **A policy implication**, in the Discussion: a participation quorum counts
  indifferent and opposed abstainers alike and can make staying home more
  effective than voting NO; an approval quorum keeps a threshold of support
  without that incentive, and discouraged turnout less in the experiments of
  Aguiar-Conraria, Magalhães and Vanberg (2016; abstract checked on RePEc).

To keep exactly 5 pages with each figure next to its text, the Inference
subsection was folded into statistical conclusion validity (nothing lost), and
details already in the SI were cut (the covariate and the without-Q1 values,
inside the robustness range; the list of covariate sources; the panel's row
count). 5 pages, 2,940 counted words. No estimate changed.

## Step 17. Ready to go public (29 November)

Before the repository was made public we removed what would confuse a visitor,
without deleting it: everything stays in the git history, and the tag
`preliminary-analysis` points to the last version that still has it.

- **Removed from the tree:** `preliminary analysis/` (the proposal-stage
  package, with superseded numbers and its own copy of the raw data, 144 MB) and
  the check that compared the new code with it
  (`scripts/checks/check_against_preliminary.R`, `check_reproduction.csv`; it
  passed on 16 November, Step 5); `paper/outline.md` (the internal plan of the
  report); `collaborators/` (the group's section drafts, with superseded
  numbers); the slides of the 19 November briefing; and the group's speaker
  guide for the final presentation (internal rehearsal material).
- **README rewritten** for readers outside the group: what the project asks and
  finds, where to read it, how to reproduce it, the data and their sources, the
  team and the use of AI. The internal sections (status line, how we work,
  roadmap, open decisions, changelog) are gone; this log keeps the history.

The report, the SI Appendix, the slides, the code, the data and every output are
unchanged.

## Step 18. Slide wording after the group's last meeting (29 November)

Three wording changes to the slides, agreed by the group the day before the
presentation:

- **Limitations (slide 17).** "The headline (elector-weighted) gap is fragile"
  read as stronger than the evidence. It now says the elector-weighted gap is
  the more sensitive one: differences of the size seen in March 2026 would
  shrink it, while the unweighted gap stays negative under every correction.
  This is what the report says (March 2026 differences shrink the weighted gap
  to −1.7; the unweighted one stays at −6.3 or below).
- **Weighted vs unweighted (appendix).** "The more fragile one" becomes "the
  more sensitive one", to match.
- **What the net shortfall measures (appendix slide 20).** "Where fewest
  electors live abroad" becomes "where fewest registered voters live abroad".
  The groups are formed by the share of people on the mayoral roll but not on
  the referendum roll (Italians registered abroad and EU citizens), so
  "registered" is kept: these are people on the rolls, not people who voted.

No number changed. The PDF of the slides in release v1.0 is replaced by hand.

## Step 19. Slide 6 layout (30 November)

On the calendar slide (slide 6), the timeline of eight referendums was slightly
wider than the slide, so its last box ("after (removed)") ran past the right
edge. The dates are now a little closer together and the labels and boxes
slightly narrower; font sizes and wording are unchanged. The PDF of the slides
in release v1.0 is replaced by hand.

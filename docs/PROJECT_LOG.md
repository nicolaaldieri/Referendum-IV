# Project log

A plain-language record of what we did, in order, and why. It is meant for the
whole group: read it top to bottom to follow the project from the first data file
to the current state, for example before the presentation.

- New entries go at the bottom. Add one whenever a pull request is merged.
- The design itself is in the [README](../README.md).
- What each variable means is in `data/processed/panel_codebook.csv`.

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

---

## What comes next

| Stage | Content |
|---|---|
| 4 | Bounds on the outcome at higher turnout, and the Bayesian model. |
| 5 | Paper (3,000 words), supplement, slides. |

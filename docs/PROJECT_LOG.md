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

  These people were at the polling station and still abstained. So abstainers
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

---

## What comes next

| Stage | Content |
|---|---|
| 2 | Main estimates: effect on turnout, how compliers vote, ballot refusal, the quorum against no-quorum contrast. First results for the TA meeting. |
| 3 | Robustness checks, differences across groups, replication of Armillei & Cavallotti (2021), the 2009 and 2025 referendums. |
| 4 | Bounds on the outcome at higher turnout, and the Bayesian model. |
| 5 | Paper (3,000 words), supplement, slides. |

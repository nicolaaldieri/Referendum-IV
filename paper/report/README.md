# Final report

The report and its SI Appendix, published with the final version on
25 November 2026. The compiled PDFs are here, so nobody needs LaTeX to read them.

| File | What it is |
|---|---|
| `main.pdf` (from `main.tex`) | The report: 5 pages, 2,811 counted words (limit 3,000; the abstract does not count). Four figures and two tables in the main text: Table 1 (the estimates) across the top of a page, the others one column wide right after the paragraph that discusses them; figures and numeric tables come straight from `output/`; the preamble gives the 2025 PNAS template the look of the course's past PNAS-format reports |
| `supplement.pdf` (from `supplement.tex`) | SI Appendix: sections S1–S12, Figs. S1–S7, Tables S1–S28 |
| `references.bib` | Every reference, each checked against the publisher's record, the original document or the official page (the DOI or source is in a comment above each entry) |
| `make_tables.R` | Writes every table in `tables/` from `../../output/tables/`, so no number in a table is typed by hand |
| `tables/` | The tables written by `make_tables.R` (and `si_numbers.tex`, the numbers quoted in the SI text) |
| `wordcount.sh` | Counts words: every section with its heading, and Table 2, which is made of words; the abstract (shown separately), captions, numeric tables, references and the SI do not count. Also prints the count by section and subsection |
| `latexmkrc` | Tells LaTeX where to find the PNAS class and styles (`../pnas-template/`) |

## Building the PDFs

The PNAS class is not on CTAN and is not in this repository. Download the
Overleaf template "Template for preparing your research report submission to
PNAS using Overleaf" (2025 version, research report), and put its files
(`pnas-new.cls`, `pnasresearcharticle.sty`, `pnas-new.bst`, `jabbrv*`) unchanged
in `paper/pnas-template/`. Then, from this folder:

```sh
Rscript make_tables.R        # tables from the latest results in output/tables/
latexmk supplement.tex       # first: main.tex reads the SI's table and figure numbers
latexmk main.tex
./wordcount.sh
```

Figures are read directly from `../../output/figures/`. If a script in
`scripts/` is rerun, rebuild here to pick up the new results.

## Who wrote what

Sections were drafted by the group as agreed on 19 November 2026 (see the
Team table in the repository README); the drafts are in `../../collaborators/`,
with a note on how each was used. Nicola joined and formatted the report.

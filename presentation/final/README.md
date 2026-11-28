# Final presentation

The 12-minute presentation of Monday 30 November 2026 (Group 13, Class 21).

| File | What it is |
|---|---|
| `slides.pdf` | The slides: 20 main slides (six parts, one per speaker, in the order of the README's Team table), then an appendix of 31 slides for questions. Each main slide has buttons to the appendix slides that answer the likely questions, and every appendix slide has a button back. |
| `slides.tex` | Its LaTeX source. |
| `make_slide_figures.R` | Draws the figures made for the slides (`figures/`): EU and Italian turnout in European elections, the maps of concurrent municipalities, Figures 1 to 4 of the paper redrawn at slide size, and the robustness plot. |
| `make_slide_tables.R` | Writes the slide tables (`tables/`): the main results with first stage, reduced forms, 2SLS and OLS, and the scenario under every check. |

**Speakers.** Georgina Margaret Smiles (puzzle and contribution), Tommaso Maria
Bertolusso (data; limitations), Nicola Aldieri (design and results), Pietro De
Giosa (validity), Francesco Litterio (conclusion and further research).

**Numbers.** Nothing is re-estimated here. The scripts read the tables in
`output/tables/`, the panel and the ISTAT boundaries in `data/`; the appendix
also uses the SI tables of `paper/report/tables/` and figures of
`output/figures/`, so every number is the one in the report.

**Build** (from `presentation/final/`; the maps need the R package `sf`):

```sh
Rscript make_slide_figures.R
Rscript make_slide_tables.R
latexmk -pdf slides.tex
```

**Sources added for the slides.** European Parliament election turnout
(EU total and Italy, 1979–2024) from the Parliament's official results site,
results.elections.europa.eu/en/turnout/ (final results, consulted 27 November
2026). References used only in the slides: Hansford & Gomez (2010, *APSR*), de
Chaisemartin & D'Haultfœuille (2018, *Review of Economic Studies*) and Andrews,
Stock & Sun (2019, *Annual Review of Economics*).

**Layout.** The slides use the Madrid theme of the LaTeXTemplates "Beamer
Presentation" template (v1.0, CC BY-NC-SA 3.0), in 16:9 and with the colours
of the paper's figures. The template file itself stays local.

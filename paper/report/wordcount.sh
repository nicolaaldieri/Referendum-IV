#!/bin/sh
# Word count of the report as agreed in paper/outline.md: the abstract and every
# section (with its heading) count; title, authors, keywords, captions, tables of
# numbers, references and the SI Appendix do not. Table 2 is made of words, not
# numbers, so its cells are counted too (texcount skips floats, so they are
# counted separately here). Run from paper/report/.
# The introduction has no heading (PNAS style): the body is counted from the
# comment line "% Introduction: no heading" to the bibliography.
abs=$(sed -n '/\\begin{abstract}/,/\\end{abstract}/p' main.tex | texcount -brief -q - 2>/dev/null | awk -F'+' '{print $1}')
body=$(sed -n '/^% Introduction: no heading/,/\\bibliography{references}/p' main.tex | texcount -brief -q - 2>/dev/null | awk -F'[+ ]' '{print $1+$2}')
tab2=$(sed -n '/^Assumption & Meaning/,/^\\bottomrule/p' main.tex | sed 's/\\\\//g; s/&/ /g; s/\\[a-zA-Z]*//g; s/[{}~]/ /g' | wc -w | tr -d ' ')
echo "Abstract: $abs words"
echo "Sections (text + headings): $body words"
echo "Table 2 (assumptions, a table of words): $tab2 words"
echo "Total counted: $((abs + body + tab2)) words (limit 3,000)"

#!/bin/sh
# Word count of the report: every section (with its heading) counts; the
# abstract (reported separately, as instructors told the group on 28 November
# 2026), title, authors, keywords, captions, tables of numbers, references and
# the SI Appendix do not. Table 2 is made of words, not
# numbers, so its cells are counted too (texcount skips floats, so they are
# counted separately here). Run from paper/report/.
# The introduction has no heading (PNAS style): the body is counted from the
# comment line "% Introduction: no heading" to the bibliography.
abs=$(sed -n '/\\begin{abstract}/,/\\end{abstract}/p' main.tex | texcount -brief -q - 2>/dev/null | awk -F'+' '{print $1}')
body=$(sed -n '/^% Introduction: no heading/,/\\bibliography{references}/p' main.tex | texcount -brief -q - 2>/dev/null | awk -F'[+ ]' '{print $1+$2}')
tab2=$(sed -n '/^Assumption &/,/^\\bottomrule/p' main.tex | sed 's/\\\\//g; s/&/ /g; s/\\[a-zA-Z]*//g; s/[{}~]/ /g' | wc -w | tr -d ' ')
echo "Abstract (not counted): $abs words"
echo "Sections (text + headings): $body words"
echo "Table 2 (assumptions, a table of words): $tab2 words"
echo "Total counted: $((body + tab2)) words (limit 3,000)"

# By part, with the same counting rule: the body split at each \section* and
# \subsection* line (a section's total includes its subsections).
tmp=$(mktemp -d)
sed -n '/^% Introduction: no heading/,/\\bibliography{references}/p' main.tex | awk -v d="$tmp" '
  /^% Introduction: no heading/ { n++; f = d "/" n; print n "\tS\tIntroduction" >> (d "/labels"); next }
  /^\\section\*\{/    { n++; f = d "/" n; t = $0; sub(/^\\section\*\{/, "", t); sub(/\}.*/, "", t); print n "\tS\t" t >> (d "/labels") }
  /^\\subsection\*\{/ { n++; f = d "/" n; t = $0; sub(/^\\subsection\*\{/, "", t); sub(/\}.*/, "", t); print n "\tU\t" t >> (d "/labels") }
  f != "" { print > f }'
echo
echo "By part (words, same rule as above; abstract not counted):"
while IFS="$(printf '\t')" read -r n kind title; do
  w=$(texcount -brief -q "$tmp/$n" 2>/dev/null | awk -F'[+ ]' '{print $1+$2}')
  echo "$kind $title $w" >> "$tmp/counts"
done < "$tmp/labels"
awk -v tab2="$tab2" '
  { w = $NF; kind = $1; $1 = ""; $NF = ""; sub(/^ +/, ""); sub(/ +$/, "")
    if (kind == "S") { sec++; name[sec] = $0; tot[sec] = w; sub_[sec] = "" }
    else { tot[sec] += w; sub_[sec] = sub_[sec] sprintf("      %-60s %5d\n", $0, w) } }
  END { for (i = 1; i <= sec; i++) { printf "  %-62s %5d\n", name[i], tot[i]; printf "%s", sub_[i] }
        printf "  %-62s %5d\n", "Table 2 (assumptions)", tab2 }' "$tmp/counts"
rm -rf "$tmp"

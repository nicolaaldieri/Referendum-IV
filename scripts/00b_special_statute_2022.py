"""
Build the list of special-statute-region municipalities that held municipal
elections on 12 June 2022, the day of the five justice referendums. The
Ministry's files (Eligendo comunali-20220612) cover only ordinary-statute
regions and Sardinia, so these lists are needed for the national scenario of
06_bounds_bayes.R ("universal concurrency"): they say which municipalities of
Sicily and Friuli-Venezia Giulia already had a mayoral election that day.
Until 23 Nov 2026 we inferred them from a jump in referendum turnout; the
official lists replace that rule (the rule is kept only as a check).

Sources (official, saved in data/raw/municipal/special_statute_20220612/):
  - Sicily: press release of the Regione Siciliana of 1 April 2022, which
    lists the 120 municipalities called to vote on 12 June 2022 by province;
    the press release of 10 June 2022 confirms that the 120 voted.
  - Friuli-Venezia Giulia: list of the 33 municipalities called to vote in
    2022 (regional office for local authorities, PDF). The regional election
    portal (FVG_elezioni.json, saved with the 2020 sources) has results for
    32 of them on 12/06/2022: in Vito d'Asio the election was held that day
    but was void because too few electors voted, so it counts as concurrent
    (electors came to vote for the mayor).
  - Valle d'Aosta: municipal elections of 2022 were held on 15 May (decree
    no. 151 of 14 March 2022, BU no. 13), not on 12 June: none concurrent.
  - Trentino-Alto Adige: no municipal election on 12 June 2022 (none is
    listed for that day; general municipal elections were in 2020 and 2025).
ISTAT codes come from the ISTAT boundaries of 1 January 2020
(data/raw/covariates/boundaries/Limiti01012020_g.zip); no municipality of
Sicily or Friuli-Venezia Giulia changed between 2020 and 2022.

Requires: Python 3 (standard library) and `pdftotext` (poppler).
Run from scripts/:   python3 -I 00b_special_statute_2022.py
Output: data/processed/special_statute_comunali_20220612.csv
"""
import csv
import html
import json
import re
import struct
import subprocess
import unicodedata
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "data/raw/municipal/special_statute_20220612"
SRC20 = ROOT / "data/raw/municipal/special_statute_20200920"
BND = ROOT / "data/raw/covariates/boundaries/Limiti01012020_g.zip"
OUT = ROOT / "data/processed/special_statute_comunali_20220612.csv"

SIC_HTML = SRC / "Sicilia_comunicato_2022-04-01_120_comuni_al_voto.html"
FVG_PDF = SRC / "FVG_Comuni_elezioni_2022.pdf"
FVG_ELE = SRC20 / "FVG_elezioni.json"
FVG_COM = SRC20 / "FVG_COMUNI_REG.json"

# Names written differently in the sources and in ISTAT's list
ALIASES = {"santacrocedicamerina": "santacrocecamerina"}
SIC_PROVINCES = {"Agrigento": 10, "Caltanissetta": 7, "Catania": 20, "Enna": 4, "Messina": 38,
                 "Palermo": 28, "Ragusa": 6, "Siracusa": 5, "Trapani": 2}


def read_dbf(raw: bytes):
    n = struct.unpack("<I", raw[4:8])[0]
    hl, rl = struct.unpack("<HH", raw[8:12])
    fields, i = [], 32
    while raw[i] != 0x0D:
        fields.append((raw[i:i + 11].split(b"\0")[0].decode(), raw[i + 16]))
        i += 32
    rows = []
    for r in range(n):
        rec, p, d = raw[hl + r * rl: hl + (r + 1) * rl], 1, {}
        for name, length in fields:
            d[name] = rec[p:p + length].decode("utf-8", "replace").strip()
            p += length
        rows.append(d)
    return rows


def norm(s: str) -> str:
    s = unicodedata.normalize("NFKD", s.replace("’", "'"))
    s = "".join(c for c in s if not unicodedata.combining(c))
    s = re.sub(r"[^a-z]", "", s.lower())
    return ALIASES.get(s, s)


# --- ISTAT reference: municipalities on 1 Jan 2020 --------------------------
with zipfile.ZipFile(BND) as z:
    dbf = z.read("Limiti01012020_g/Com01012020_g/Com01012020_g_WGS84.dbf")
ref = {}  # (region code, normalised name) -> record
for m in read_dbf(dbf):
    for nm in [m["COMUNE"]] + re.split(r"[/-]", m["COMUNE"]):
        ref.setdefault((m["COD_REG"].lstrip("0"), norm(nm)), m)


def match(region_code: str, name: str):
    for cand in [name] + re.split(r"[/-]", name):
        hit = ref.get((region_code, norm(cand)))
        if hit:
            return hit
    raise SystemExit(f"No ISTAT match for '{name}' (region {region_code})")


rows = []

# --- Sicily (region 19) -----------------------------------------------------
page = SIC_HTML.read_text(encoding="utf-8")
body = re.search(r"<article.*?</article>", page, re.S).group(0)
text = html.unescape(re.sub(r"<[^>]+>", " ", body))
text = re.sub(r"\s+", " ", text)
start = text.index("Questo l'elenco") if "Questo l'elenco" in text else text.index("Questo l’elenco")
text = text[start:]
for prov, expected in SIC_PROVINCES.items():
    # "Agrigento (10 Comuni): Aragona (sistema maggioritario, 12, 14), Bivona (...) ... e X (...)."
    m = re.search(rf"{prov} \((\d+) Comuni\): (.*?\))\.", text)
    assert m and int(m.group(1)) == expected, prov
    names = re.findall(r"(?:^|\),\s*|\)\s+e\s+)([^(),]+?)\s*[(,]\s*(?:sistema\s+)?(?:maggioritario|proporzionale)",
                       m.group(2))
    assert len(names) == expected, (prov, len(names), names)
    for name in names:
        hit = match("19", name.strip())
        rows.append({
            "pro_com_t": hit["PRO_COM_T"], "comune_istat": hit["COMUNE"],
            "regione": "Sicilia", "provincia": prov, "name_in_source": name.strip(),
            "voted_20220612": 1, "note": "",
            "source": "Regione Siciliana, press releases of 1 April and 10 June 2022",
        })

# --- Friuli-Venezia Giulia (region 6) ---------------------------------------
out = subprocess.run(["pdftotext", "-layout", str(FVG_PDF), "-"], check=True,
                     capture_output=True, text=True).stdout
fvg = []
for line in out.splitlines():
    m = re.match(r"^([A-Z][A-Z' ]+?)\s{2,}.*?\s([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+\d+\s+\d+\s+\d+\s*$", line)
    if m:
        fvg.append(m.group(1).strip())
assert len(fvg) == 33, (len(fvg), fvg)
portal = {c["id_struttura"]: c["nome"] for c in json.loads(FVG_COM.read_text(encoding="utf-8"))}
with_results = {norm(portal[e["id_struttura"]].split("/")[0])
                for e in json.loads(FVG_ELE.read_text(encoding="utf-8")) if e["data_elezione"] == "12/06/2022"}
assert len(with_results) == 32
for name in fvg:
    hit = match("6", name.title())
    in_portal = norm(name) in with_results
    rows.append({
        "pro_com_t": hit["PRO_COM_T"], "comune_istat": hit["COMUNE"],
        "regione": "Friuli-Venezia Giulia", "provincia": "", "name_in_source": name,
        "voted_20220612": 1,
        "note": "" if in_portal else "Election held on 12 June 2022 but void (municipal turnout quorum not met); no results on the regional portal",
        "source": "Regione FVG, Comuni_elezioni_2022.pdf; elezioni.regione.fvg.it (elezioni.json)",
    })
assert sum(r["note"] != "" for r in rows) == 1   # only Vito d'Asio

codes = [r["pro_com_t"] for r in rows]
assert len(codes) == len(set(codes)) == 153, "duplicate or missing ISTAT codes"

OUT.parent.mkdir(parents=True, exist_ok=True)
with OUT.open("w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]))
    w.writeheader()
    w.writerows(sorted(rows, key=lambda r: r["pro_com_t"]))
by_reg = {}
for r in rows:
    by_reg[r["regione"]] = by_reg.get(r["regione"], 0) + 1
print(f"Wrote {OUT.relative_to(ROOT)}: {len(rows)} municipalities that voted on 12 June 2022")
for k, v in by_reg.items():
    print(f"  {k}: {v}")

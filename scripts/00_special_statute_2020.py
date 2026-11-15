"""
Build the list of special-statute-region municipalities that held municipal
elections on 20-21 September 2020, the same days as the constitutional
referendum. Eligendo's comunali-20200920 file covers only ordinary-statute
regions (606 municipalities), so these are needed to code the concurrency
treatment for the whole country (Armillei & Cavallotti 2021 replication).

Sources (official, saved in data/raw/municipal/special_statute_20200920/):
  - Trentino-Alto Adige: Decreto del Presidente della Regione 13 luglio 2020,
    n. 33 (Bollettino Ufficiale n. 32 del 6 agosto 2020), which lists the
    158 Trento + 113 Bolzano municipalities called to vote.
    Bondone and Terragnolo did not vote (no lists filed; elections postponed).
  - Valle d'Aosta: regional statistical yearbook 2021, Tavola 9.2 "Elezioni
    comunali - 20/21 settembre 2020" (results for the 66 municipalities that
    voted). The convening decree (BU n. 45, 21 July 2020) is kept for reference.
  - Friuli-Venezia Giulia: regional election portal elezioni.regione.fvg.it,
    JSON catalogue of elections (elezioni.json) and municipality list
    (COMUNI_REG.json); elections dated 20/09/2020.
ISTAT codes come from the ISTAT boundaries of 1 January 2020
(data/raw/covariates/boundaries/Limiti01012020_g.zip).

Requires: Python 3 (standard library) and `pdftotext` (poppler).
Run from scripts/:   python3 -I 00_special_statute_2020.py
Output: data/processed/special_statute_comunali_20200920.csv
"""
import csv
import io
import json
import re
import struct
import subprocess
import unicodedata
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "data/raw/municipal/special_statute_20200920"
BND = ROOT / "data/raw/covariates/boundaries/Limiti01012020_g.zip"
OUT = ROOT / "data/processed/special_statute_comunali_20200920.csv"

TAA_PDF = SRC / "TAA_DPReg_2020-07-13_n33_convocazione.pdf"
VDA_PDF = SRC / "VdA_annuario2021_tavola9-2_comunali2020.pdf"
FVG_ELE = SRC / "FVG_elezioni.json"
FVG_COM = SRC / "FVG_COMUNI_REG.json"
TAA_NOT_VOTED = {"Bondone", "Terragnolo"}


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
    return re.sub(r"[^a-z]", "", s.lower())


def pdf_text(path: Path) -> list[str]:
    out = subprocess.run(["pdftotext", "-layout", str(path), "-"],
                         check=True, capture_output=True, text=True).stdout
    return out.splitlines()


# --- ISTAT reference: municipalities on 1 Jan 2020 --------------------------
with zipfile.ZipFile(BND) as z:
    dbf = z.read("Limiti01012020_g/Com01012020_g/Com01012020_g_WGS84.dbf")
istat = read_dbf(dbf)
ref = {}  # (region code, normalised name) -> record
for m in istat:
    for nm in [m["COMUNE"]] + m["COMUNE"].split("/"):
        ref.setdefault((m["COD_REG"].lstrip("0"), norm(nm)), m)


def match(region_code: str, name: str):
    for cand in [name] + name.split("/"):
        hit = ref.get((region_code, norm(cand)))
        if hit:
            return hit
    raise SystemExit(f"No ISTAT match for '{name}' (region {region_code})")


rows = []

# --- Trentino-Alto Adige (region 4) ----------------------------------------
left = [l[:77].rstrip() for l in pdf_text(TAA_PDF)]   # Italian column only
i_tn = next(i for i, l in enumerate(left) if "Comuni della provincia di Trento:" in l)
i_bz = next(i for i, l in enumerate(left) if "Comuni della provincia di Bolzano:" in l)
i_end = next(i for i, l in enumerate(left) if "2. L’eventuale turno" in l)


def decree_items(lines):
    lines = [l.strip() for l in lines
             if l.strip() and not l.strip().startswith("Bollettino Ufficiale")]
    s = ""
    for l in lines:  # a trailing hyphen may be a syllable break or a real hyphen
        s = s[:-1] + "\x00" + l if s.endswith("-") else (s + " " + l if s else l)
    items = [x.strip().rstrip(".") for x in s.split(",") if x.strip()]
    out = []
    for x in items:
        for cand in (x.replace("\x00", ""), x.replace("\x00", "-")):
            try:
                out.append((cand, match("4", cand)))
                break
            except SystemExit:
                continue
        else:
            raise SystemExit(f"No ISTAT match for decree item '{x}'")
    return out


for prov, lo, hi in (("Trento", i_tn, i_bz), ("Bolzano", i_bz, i_end)):
    block = left[lo:hi]
    block[0] = block[0].split(":", 1)[1]
    items = decree_items(block)
    expected = 158 if prov == "Trento" else 113
    assert len(items) == expected, (prov, len(items))
    for name, m in items:
        voted = name not in TAA_NOT_VOTED
        rows.append({
            "pro_com_t": m["PRO_COM_T"], "comune_istat": m["COMUNE"],
            "regione": "Trentino-Alto Adige", "provincia": prov,
            "name_in_source": name, "voted_20200920": int(voted),
            "note": "" if voted else "Called to vote but no lists filed; election postponed",
            "source": "DPReg TAA 13/07/2020 n. 33 (BU n. 32, 06/08/2020)",
        })

# --- Valle d'Aosta (region 2) -----------------------------------------------
vda = []
for l in pdf_text(VDA_PDF):
    m = re.match(r"^(\S.*?)\s{2,}[\d.]+\s+[\d.]+\s+[\d.]+\s+[\d.]+\s+[\d,]+%", l)
    if m:
        vda.append(m.group(1).strip())
assert len(vda) == 66, len(vda)
for name in vda:
    m = match("2", name)
    rows.append({
        "pro_com_t": m["PRO_COM_T"], "comune_istat": m["COMUNE"],
        "regione": "Valle d'Aosta", "provincia": "Aosta",
        "name_in_source": name, "voted_20200920": 1, "note": "",
        "source": "Regione VdA, Annuario statistico 2021, Tavola 9.2",
    })

# --- Friuli-Venezia Giulia (region 6) ---------------------------------------
elez = json.loads(FVG_ELE.read_text(encoding="utf-8"))
coms = {c["id_struttura"]: c["nome"] for c in json.loads(FVG_COM.read_text(encoding="utf-8"))}
fvg = sorted(coms[e["id_struttura"]] for e in elez if e["data_elezione"] == "20/09/2020")
assert len(fvg) == 11, len(fvg)
for name in fvg:
    m = match("6", name)
    rows.append({
        "pro_com_t": m["PRO_COM_T"], "comune_istat": m["COMUNE"],
        "regione": "Friuli-Venezia Giulia", "provincia": "",
        "name_in_source": name, "voted_20200920": 1, "note": "",
        "source": "elezioni.regione.fvg.it (elezioni.json, COMUNI_REG.json)",
    })

codes = [r["pro_com_t"] for r in rows]
assert len(codes) == len(set(codes)), "duplicate ISTAT codes"

OUT.parent.mkdir(parents=True, exist_ok=True)
with OUT.open("w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]))
    w.writeheader()
    w.writerows(sorted(rows, key=lambda r: r["pro_com_t"]))

voted = [r for r in rows if r["voted_20200920"]]
by_reg = {}
for r in voted:
    by_reg[r["regione"]] = by_reg.get(r["regione"], 0) + 1
print(f"Wrote {OUT.relative_to(ROOT)}: {len(rows)} rows, {len(voted)} voted on 20-21 Sep 2020")
for k, v in by_reg.items():
    print(f"  {k}: {v}")

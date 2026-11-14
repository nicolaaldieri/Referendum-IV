"""Extract a ZIP archive with ASCII-sanitised member names (run with python3 -I).

Usage: python3 -I extract_zip.py <archive.zip> <output_dir>
Member names are transliterated to ASCII (accents dropped), path separators are
flattened to '__', and any characters other than letters, digits, '.', '-', '_'
are replaced by '_'. Inner ZIP archives are extracted recursively into
<output_dir>/<inner_name_without_.zip>/. Nothing outside <output_dir> is written.
"""
import io
import os
import re
import sys
import unicodedata
import zipfile


def clean(name: str) -> str:
    name = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode("ascii")
    name = name.replace("/", "__").replace("\\", "__")
    name = re.sub(r"[^A-Za-z0-9._-]", "_", name)
    return name.strip("._") or "member"


def extract(zf: zipfile.ZipFile, out: str, depth: int = 0) -> int:
    os.makedirs(out, exist_ok=True)
    n = 0
    for info in zf.infolist():
        if info.is_dir():
            continue
        raw = info.filename
        if not (info.flag_bits & 0x800):  # not flagged UTF-8: decode as cp437 -> try latin1
            try:
                raw = info.filename.encode("cp437").decode("latin1")
            except Exception:
                pass
        target = os.path.join(out, clean(raw))
        data = zf.read(info)
        if target.lower().endswith(".zip") and depth < 3:
            with zipfile.ZipFile(io.BytesIO(data)) as inner:
                n += extract(inner, target[:-4], depth + 1)
        else:
            with open(target, "wb") as fh:
                fh.write(data)
            n += 1
    return n


if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    with zipfile.ZipFile(src) as zf:
        print(f"{extract(zf, dst)} files extracted")

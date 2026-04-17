import re
import subprocess
from pathlib import Path

pdf_path = Path("main.pdf")
result = subprocess.run(
    ["pdftotext", "-enc", "UTF-8", str(pdf_path), "-"],
    capture_output=True,
    text=True,
    errors="ignore",
)
text = result.stdout
pages = text.split("\f")

keys = (
    "Ажлын төлөвлөгөө",
    "Удиртгал",
    "Судалгааны",
    "Арга зүй",
    "Товчлол",
    "Ном зүй",
    "Дүгнэлт",
)

arabic_marked = []
for i, p in enumerate(pages, 1):
    lines = [x.strip() for x in p.splitlines() if x.strip()]
    if not lines:
        continue
    first = lines[0][:80]
    last = lines[-1]
    m = re.fullmatch(r"[ivxlcdm]+|\d+", last.lower())
    mark = last if m else "-"

    show = any(k in p for k in keys) or mark != "-"
    if show:
        print(f"PDF_PAGE={i:02d} PRINTED={mark} HEAD={first}")

    if re.fullmatch(r"\d+", mark):
        arabic_marked.append(int(mark))

if arabic_marked:
    print(f"ARABIC_MIN={min(arabic_marked)} ARABIC_MAX={max(arabic_marked)} ARABIC_COUNT_RANGE={max(arabic_marked)-min(arabic_marked)+1}")
else:
    print("ARABIC_MARKS_NOT_FOUND")

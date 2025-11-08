import csv
from pathlib import Path

metadata_path = Path("../tex_output/metadata.csv")
latex_path = Path("../tex_output/gallery.tex")

header = r"""\documentclass{article}
\usepackage{graphicx,subcaption}
\begin{document}
\section*{Optimized Figure Gallery}
"""

footer = r"\end{document}"

rows = []

with open(metadata_path) as f:
    reader = csv.DictReader(f)
    for row in reader:
        filename = row["filename"]
        res = row["resolution"]
        orig_kb = row["original_size_kb"]
        opt_kb = row["optimized_size_kb"]
        fmt = row["format"]
        rows.append(f"""
\\begin{{figure}}[h!]
  \\centering
  \\includegraphics[width=0.8\\textwidth]{{../output/{Path(filename).stem}.png}}
  \\caption{{\\textbf{{{filename}}}: {res}, {fmt}, size ↓ from {orig_kb} KB → {opt_kb} KB.}}
\\end{{figure}}
\\clearpage
""")

with open(latex_path, "w") as f:
    f.write(header + "\n".join(rows) + footer)

print(f"✅ gallery.tex created at {latex_path}")


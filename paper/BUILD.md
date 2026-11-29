# Rebuild the report

The editable manuscript is `paper.md`. `scripts/build_paper.py` combines it with
`results/verification.json` and `results/analytic-details.json`. The PDF's numeric
appendices are therefore generated from the saved successful run.

With Python 3, ReportLab and DejaVu fonts installed:

```sh
python3 scripts/build_paper.py
```

If the fonts are not at `/usr/share/fonts/truetype/dejavu`, pass
`--font-dir /path/to/dejavu`. The compiler is a presentation dependency only;
certificate verification does not need ReportLab or any PDF software.

Tested PDF dependency: ReportLab 4.4.9. The PDF uses embedded fonts, a linked table
of contents, PDF bookmarks, numbered formulas, repeated table headers and page
numbers. The manuscript's `:::math` blocks are linear mathematical notation
with subscript/superscript markup for ReportLab, not LaTeX. The Markdown source
is intended to remain readable and editable without a TeX installation.

To refresh the measured evidence before rebuilding:

```sh
python3 scripts/reproduce.py
python3 scripts/build_paper.py
```

The direct beta pilot is intentionally outside that reproduction command.

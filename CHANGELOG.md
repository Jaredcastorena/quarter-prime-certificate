# Changelog

## Paper theorem revision - 2026-11-28

- Replaced the informal Section 11.1 implication with explicit candidate-set definitions, computational hypotheses H1-H2, Theorem 11.1, and a proof covering the seed, finite, junction, and analytic cases.
- Added Corollary 11.2 with a precise positive-width condition for residual decoding and its proof.
- Linked the main theorem from the README and abstract; retained the distinction from end-to-end machine formalization.
- Rebuilt the PDF from the existing verification evidence; computational sources and recorded results are unchanged.

## Public release preparation - 2026-11-28

- Added CC0 1.0 Universal public-domain dedication for the code, documentation, and paper.
- Updated rights notices, citation metadata, and paper to match.
- Prepared publication to Jaredcastorena/quarter-prime-certificate.

## Repository organization - 2026-11-28

- Split implementations, law controls, references, runners, notes, and historical experiments into dedicated directories.
- Updated relative imports and script paths; preserved the mathematical algorithms.
- Added Make targets, a concise landing README, contribution guidance, and GitHub issue/PR templates.
- Updated the manuscript and reran the complete verification after relocation.

## 0.1.0 - 2026-11-28

- Imported the supplied Bend certificate and its four JavaScript references.
- Preserved all seven supplied `.bend` files without modifications.
- Made the repository self-contained by including the reference scripts.
- Changed the analytic runner to consume a freshly generated reference-output
  file, avoiding the Node synchronous subprocess EPERM failure observed here.
- Reproduced all kernel, seed, finite, analytic, and reference checks.
- Added saved logs, exact statistics, a source hash manifest, and diagnostic
  analytic class/coefficient data.
- Added a detailed PDF research report, editable manuscript, PDF builder,
  mathematical references, author credits, and citation metadata.
- Initialized a local Git repository. No remote publication was performed.

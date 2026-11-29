# Cloitre quarter-exponent certificate

## 2026-11-28 - Research release

User requested a Git repository and an exhaustive accredited PDF, naming
Jared Castorena of Thinking Sand Labs. Preserve that exact supplied affiliation.

The requested Downloads directory was readable but not writable in this
session. A complete repository was prepared in this task's writable directory.
The original files were not modified. Initial import commit: 8c1b437.

All supplied Bend sources are unchanged. Four JavaScript references were brought
inside `reference/`. The analytic Bash script now runs its reference separately
and passes fresh output to the Node comparison wrapper; this resolves the Node
child-process EPERM problem without skipping independent comparison.

Full reproduction: `python3 scripts/reproduce.py`. Read `results/verification.json`
for actual versions, execution date and results. The script executes the tests;
expected constants serve only as additional coverage regressions.

Core result: 33603 predecessors, 346015 rivals, 28206 finite branch nodes;
29440 analytic comparisons, max band count 380; exact near gap
16372449184192077 at scale 10^20. Deliberate overlap and oversized-margin
controls reject. Read the paper before describing what the kernel proves.

Paper: `paper/Cloitre-Quarter-Exponent-Certificate.pdf`; source: `paper/paper.md`;
builder: `scripts/build_paper.py`. Runtime evidence is not a benchmark. No
quarter-exponent direct residual evaluator, universal kernel theorem, optimality
proof, native C/GPU build or remote publication was completed. The older
0.258p pilot is included for context and was not rerun.

## 2026-11-28 - GitHub-ready organization

Recommended repository name: `quarter-prime-certificate`. The local checkout
keeps its existing directory name. Source now lives in `src/`; closed laws and
controls in `tests/`; Python and JavaScript oracles in `reference/`; the older
0.258p pilot in `experiments/`; runner scripts in `scripts/`; detailed notes in
`docs/`. Paper and evidence remain in `paper/` and `results/`.

Use `make verify` or `make reproduce` from the repository root. Root `verify.sh`
is retained as a stable launcher. Test import paths were updated; the four
implementation files in `src/` remain byte-identical to the supplied originals.
The paper paths and saved package were refreshed. No remote has been created.

## 2026-11-28 - Authorized GitHub publication

User supplied https://github.com/Jaredcastorena/quarter-prime-certificate.git
and requested publication, an About description, topics, and a public licence.
The target was public and empty when inspected. Applied CC0 1.0 Universal as
the public-domain dedication; attribution and third-party rights are retained.
Local shell networking cannot resolve GitHub, so publication uses the connected
GitHub API. Browser access is logged out; repository metadata edits need login.

## 2026-11-28 - Main theorem presentation

Publication completed at remote commit 01333f456ecda2373469d1964c282010ba53063f.
User then requested an explicit theorem in the paper. Section 11 now defines
the candidate sets and states computational hypotheses H1-H2, Theorem 11.1
(quarter-exponent successor separation), its range-by-range proof, and
Corollary 11.2 (decoding from a sufficiently accurate residual enclosure).
The theorem retains the existing claim and computational trust boundary;
it does not add a universal Bend proof, a residual evaluator, or a prime generator.
The finite claim separates the actual residual from rivals, not every pair
of optional candidate bands. Seed coverage explicitly addresses the checker's
rejection of smaller same-sign rivals. Computational sources and recorded
verification evidence were preserved; the regenerated PDF was checked for
text completeness and rendered layout before publication.

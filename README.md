# Quarter Prime Certificate

**A reproducible Bend2 separation certificate at s = ceil(p/4).**

Jared Castorena · **Thinking Sand Labs**

Given a known complete prime prefix, this project certifies that a sufficiently
accurate signed Dirichlet-beta residual separates the next prime from its
same-sign rivals. It combines exact seed cases, an exhaustive finite bridge,
and uniform analytic interval bounds.

Read the [paper](paper/Cloitre-Quarter-Exponent-Certificate.pdf),
[mathematical details](docs/certificate.md), and
[authorship and acknowledgments](AUTHORS.md).

The main result is **Theorem 11.1 (Quarter-exponent successor separation)** in
[Section 11](paper/paper.md#112-theorem-111---quarter-exponent-successor-separation).
It states the candidate ranges, sign, containment, and strict rival separation
with explicit computational hypotheses and a proof. Corollary 11.2 explains
decoding from a sufficiently accurate residual enclosure. These are
computer-assisted mathematical statements, not universal Bend kernel proofs.

## Quick start

Requirements: **Bend 2.0.38**, Node.js, Python 3.9 or later, and Bash.
The certificate uses the installed toolchain; no package installation is part
of verification. Python 3.12.3 and Node.js v20.20.2 were used for the recorded run.

```sh
# Core certificate, including kernel checks and rejection controls
make verify

# Full independent-reference comparisons and saved results
make reproduce
```

Without Make, use `bash verify.sh` and `python3 scripts/reproduce.py`.
Commands may be launched from any directory when the script path is absolute.
See [reproduction instructions](docs/REPRODUCING.md) for individual checks.

## Results

| Check | Certified output |
| --- | --- |
| Seeds | 5 → 7, 7 → 11, 11 → 13 |
| Finite predecessors | 33,603 |
| Same-sign rivals | 346,015 |
| Finite branch nodes | 28,206 |
| Analytic comparisons | 29,440 |
| Maximum merged bands per class | 380 |
| Smallest analytic near separation | 0.00016372449184192077 |

Python integer calculations match the Bend seed and finite results. The
JavaScript BigInt reference matches all reported analytic statistics. Deliberate
overlap, sign, branch, and excessive-margin controls reject as intended.
[Recorded evidence](results/verification.json) includes commands, tool versions,
exit codes, outputs, and durations; those durations are not controlled benchmarks.

## Repository layout

| Path | Contents |
| --- | --- |
| `src/` | Bend seed, finite, arithmetic, and analytic implementations |
| `tests/` | Bend control fixtures, law statements, and proofs |
| `reference/` | Independent Python and JavaScript certificate implementations |
| `scripts/` | Verification, evidence capture, diagnostics, and PDF generation |
| `docs/` | Mathematical notes and reproduction guide |
| `paper/` | PDF, editable manuscript, and build instructions |
| `results/` | Recorded runs, exact analytic data, and source hashes |
| `experiments/` | Earlier 0.258p direct-beta pilot, separate from this certificate |

## Scope

This is a computer-assisted **separation certificate**. It does not yet include
a general quarter-exponent residual evaluator or a production prime generator.
The included kernel proofs establish eight concrete laws; the full real-valued
argument also uses documented mathematics and Dusart's prime-gap theorem. The
coefficient 1/4 is not claimed optimal.

The older direct-beta pilot uses a different exponent and is excluded from the
certificate reproduction. See [experiment notes](experiments/README.md).

## Paper, credits, and reuse

- [Paper PDF](paper/Cloitre-Quarter-Exponent-Certificate.pdf) and [editable source](paper/paper.md)
- [Build the paper](paper/BUILD.md)
- [Mathematical references](REFERENCES.md)
- [Authors and AI-assistance disclosure](AUTHORS.md)
- [Citation metadata](CITATION.cff)
- [Contribution guide](CONTRIBUTING.md)
- [Rights and license status](RIGHTS.md): [CC0 1.0 Universal](LICENSE) public-domain dedication

The mathematical context comes from Benoit Cloitre's effective-recurrence work;
this implementation and its quarter-exponent certificate are not attributed to
or endorsed by him. OpenAI's ChatGPT/Codex assistance is disclosed in the credits.

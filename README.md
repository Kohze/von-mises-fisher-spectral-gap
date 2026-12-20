# The spectral gap of the von Mises-Fisher diffusion

**Robin Gounder and Samuel Schmidt** · Preprint · 20 December 2026

[Read the manuscript (PDF)](TiltGap.pdf) · [LaTeX source](TiltGap.tex) · [Lean companion](TiltGap.lean) · [Version 1 release](https://github.com/Kohze/von-mises-fisher-spectral-gap/releases/tag/v1.0.0)

A proposed proof of Conjecture A.1 of Degond, Frouvelle and Liu on the spectral gap of the von Mises-Fisher diffusion. The paper compares the axial and transverse branches and proves strict monotonicity in concentration. Seven Lean declarations check algebraic steps. The spectral analysis is a written proof.

See [the original conjecture on page 453](https://sites.math.duke.edu/~jliu/pdf/Degond_Frouvelle_Liu_JNS_2013.pdf#page=27). The paper treats a single diffusion on the unit sphere. It makes no claim of priority.

This work does not resolve the continuum Yang–Mills mass gap. The manuscript and supporting materials were prepared with OpenAI Codex and have not undergone independent peer review.

## Check the Lean companion

The project pins Lean 4.34.1 and Mathlib commit `d13f23b723b8a846827a245b89c10fc7d3f11612`. With elan and Git installed, run the following from the repository root. The first dependency fetch requires network access.

```sh
lake update
lake exe cache get
lake env lean TiltGap.lean
```

[Verification log](verification.txt) records the source digest, compiler version, exit status and seven axiom reports. The paper describes the verification boundary in Section 4. The full result has not been formalized end to end.

## Rebuild the paper

Use a TeX installation with newtx, microtype, fancyhdr, graphics and AMS packages. Run twice for references.

```sh
pdflatex -interaction=nonstopmode -halt-on-error TiltGap.tex
pdflatex -interaction=nonstopmode -halt-on-error TiltGap.tex
```

## Numerical check

[The script](tilt109.py) uses NumPy and CuPy with a compatible NVIDIA CUDA runtime. Running `python tilt109.py` regenerates [the numerical data](tilt109.json). The three columns give the first two axial eigenvalues and the lowest transverse eigenvalue at each concentration. The script compares a 72-mode GPU calculation against selected 96-mode CPU calculations. The numerical estimates have no certified truncation error and are independent of the analytic proof.

## Verify the published version

The GitHub release includes the paper, a ZIP archive of this tree and SHA-256 digests. Check the release attestation with `gh release verify v1.0.0 --repo Kohze/von-mises-fisher-spectral-gap`. To verify extracted files with GNU coreutils, run `sha256sum -c SHA256SUMS` before rebuilding.

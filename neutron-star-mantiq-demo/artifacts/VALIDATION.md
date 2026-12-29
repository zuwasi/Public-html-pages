# Validation & Reproducibility Report

**Project:** `Mathematica-NeutronStar-Demo` (Ofengeim, Shternin & Piran, Phys. Rev. D **110**, 103046, 2024)  
**Date (UTC):** 2026-12-29  
**Evidence Framework:** `wolfram-mathematica` skill + MantiQ Factor Evidence Contract

## 1. Recorded Toolchains & Environment

| Lane | Toolchain / Version | Platform | Command | Status |
|---|---|---|---|---|
| Symbolic, Numerical & Visual | Wolfram Language `15.0.1 for Microsoft Windows (64-bit) (July 2, 2026)` | Windows 10/11 x64 | `wolframscript.exe -file build_project.wls` (19.7 s) | **PASS** (20/20 artifacts) |
| Automated Proof Audit | Wolfram Language `15.0.1` | Windows x64 | `wolframscript.exe -file proof_audit.wls` | **PASS** (34 passed, 0 failed, 4 warnings) |
| MUnit Test Suite | Wolfram MUnit `TestReport` | Windows x64 | `tests/NeutronStarTests.wlt` | **PASS** (16 passed, 0 failed) |
| Formal Verification | Lean `4.16.0` + Mathlib `v4.16.0` (`a6276f4c...`) | WSL2 Ubuntu-24.04 | `lake build` | **PASS** (21/21 theorems, 0 `sorry`, 0 warnings, 0 custom axioms) |

## 2. Symbolic & Formal Verification Results

- **Lean 4 (`FORMALLY PROVED`, `lean/NeutronStarProofs.lean`):** All **21 theorems** compiled by the Lean 4.16.0 kernel with zero placeholders (`sorry`/`admit`), zero warnings, and zero custom axioms:
  - **Eq. (1) (12 theorems):** TOV boundary identity, half-mass identity (general `a` & `a = 492/1000`), affine decomposition & parameter-`a` cancellation, strict monotonicity in `q`, scale homogeneity, global strict positivity for `q >= 1`, quadratic turning-point completion & unique maximizer (`c2 < 0`), and `unicorrns` sign equivalence.
  - **Eqs. (2)–(4) IOVM (9 theorems):** Global strict positivity of PRD Table 1 correlation denominators (`corrF_pos`, `corrF_gt_zero`), exact `gamma = (f_c/f_R)^2` cancellation (`gamma_eq_fc_over_fR_sq`), compactness ratio identity (`compactness_ratio_identity`), Eq. (3) & Eq. (4) boundary values at `rho = rho_TOV` (`eq3_boundary_at_rho_tov`, `eq4_boundary_at_rho_tov`), exact central sound-speed derivative `HasDerivAt` at `t = 1` where `a_0` cancels identically (`eq3_central_slope_equals_gamma`), and low-density pressure suppression `P(rho) < P_(high)(rho)` for `q <= 1.37` (`eq4_polyQ_neg_realistic`, `eq4_strict_suppression_below_rho_tov`).
- **Wolfram Language (`SYMBOLICALLY VALIDATED`, `proof_audit.wls`):** All 9 Eq. (1) symbolic identities + all 7 Eqs. (2)–(4) symbolic identities + 4 exact rational spot-checks + domain/turning-point/horizontal-tangent limit returned `True`.

## 2B. Semi-Analytic Inverse OV Mapping Benchmark (Eqs. 2–4, `NUMERICALLY TESTED`)

| EoS Model | Table A1 \(\rho_{\mathrm{TOV}}\) / \(P_{\mathrm{TOV}}\) / \(c_{s,\mathrm{TOV}}\) | Forward Eq. (2) \(\delta M\) / \(\delta R\) / \(\delta c_s\) [%] | IOVM Recovered \(\rho_{\mathrm{TOV}}\) / \(P_{\mathrm{TOV}}\) / \(c_{s,\mathrm{TOV}}\) | IOVM \(\delta\rho\) / \(\delta P\) / \(\delta c_s\) [%] | Round-Trip Rel. Err |
|---|---|---:|---|---:|---:|
| `PCPFDDG(BSk24)` | `8.10` / `4.15` / `0.955` | `+0.29` / `-0.13` / `-1.42` | `8.09` / `4.09` / `0.933` | `-0.07` / `-1.43` / `-2.32` | `< 10⁻¹⁵` |
| `OGHF(NL3ωρ)` | `5.73` / `2.85` / `0.889` | `+0.24` / `-0.75` / `+1.38` | `5.66` / `2.72` / `0.881` | `-1.15` / `-4.49` / `-0.95` | `< 10⁻¹⁵` |
| `BFH(QHC19-A)` | `9.63` / `3.66` / `0.781` | `+0.12` / `+2.14` / `+0.57` | `10.04` / `4.10` / `0.824` | `+4.26` / `+11.89` / `+5.48` | `< 10⁻¹⁵` |

*Audit note:* PRD Table 1 uses `d_R = +0.357 > 0` (globally positive `f_R` across all `P_TOV > 0, rho_TOV > 0`), whereas `pshternin/unicorrns` `unicorn.py` uses a slightly different refit (`vecR d = -0.07410`, which crosses zero near `P_TOV ≈ 0.0102` at `rho_TOV = 8`). Canonical PRD Table 1 is used here and achieves smaller errors on both hadronic models (`BSk24`: Fwd `R_TOV` `-0.13%` vs `-0.42%`, IOVM `P_TOV` `-1.43%` vs `-4.13%`; `OGHF(NL3ωρ)`: Fwd `R_TOV` `-0.75%` vs `-1.32%`, IOVM `P_TOV` `-4.49%` vs `-8.81%`), while `unicorrns` gives slightly lower `R_TOV`/`P_TOV` error on hybrid `BFH(QHC19-A)` (`+1.54%` vs `+2.14%` Fwd `R_TOV`; `+7.87%` vs `+11.89%` IOVM `P_TOV`).

## 3. Empirical CompOSE Benchmark & Residual Analysis (`NUMERICALLY TESTED`)

Zenodo record `10.5281/zenodo.12819983` (Ref. [53], CC-BY-4.0) provides the authors' observational Bayesian posterior samples (`chain4b.txt`, `RMnormal.txt`, `MRcurvessamples.txt`), not individual EoS exact M-R tables. Official exact `eos.mr` tables were therefore retrieved from **CompOSE** (`https://compose.obspm.fr/`) for the two public models and validated with SHA-256 hashes (see `data_manifest.json`).

Relative residual definition:
\[
\delta R(M) = 100 \times \frac{R_{\mathrm{fit}}(M) - R_{\mathrm{ref}}(M)}{R_{\mathrm{ref}}(M)}\;[\%], \qquad \mathrm{rRMS} = \sqrt{\frac{1}{N}\sum_{i=1}^{N} \delta R(M_i)^2}.
\]

| EoS Model | Exact Table Source | Common Range [\(M_\odot\)] | \(N\) | CompOSE Full-Prec rRMS / Max [%] | Table A1 Rounded Params rRMS / Max [%] | Paper Table A1 Reported rRMS / Max [%] |
|---|---|---|---:|---:|---:|---:|
| `PCPFDDG(BSk24)` | CompOSE ID 253 `PCP(BSK24)` `eos.mr` | \([1.005, 2.279]\) | 139 | **0.164% / 0.302%** | 0.317% / 1.251% | 0.12% / 0.19% |
| `BFH(QHC19-A)` | CompOSE ID 150 `BFH(QHC19-A)` `eos.mr` | \([1.007, 1.930]\) | 99 | **0.370% / 0.557%** | 0.464% / 0.660% | 0.32% / 0.59% |
| `OGHF(NL3ωρ)` | Ref. [72] author-private (not on Zenodo/CompOSE) | N/A | N/A | N/A | N/A | **0.090% / 0.22%** *(reported by authors)* |

### Explaining the Small Residual Differences vs. Table A1
1. **Parameter rounding:** Table A1 rounds \((M_{\mathrm{TOV}}, R_{\mathrm{TOV}}, R_{1/2})\) to 2 decimal places. For `BSk24`, CompOSE gives \(M_{\mathrm{TOV}} = 2.2788\,M_\odot\), \(R_{\mathrm{TOV}} = 11.043\,\mathrm{km}\) (vs. Table A1's `2.28`, `11.07` km from Pearson et al. 2018 TOV integration). Using rounded `2.28` near the vertical TOV boundary shifts \(\sqrt{1 - M/M_{\mathrm{TOV}}}\) sharply, raising the max point error from `0.302%` to `1.251%`.
2. **Grid sampling & TOV discretization:** CompOSE's native `eos.mr` grid is spaced in central density rather than uniformly in mass. Evaluating on a 1,000-point uniform mass grid gives nearly identical sub-percent residuals (recorded in `exports/validation_results.json`).
3. **Hyperonic `OGHF(NL3ωρ)` provenance:** Hyperonic `OGHF(NL3ωρ)` (Ref. [72], \(M_{\mathrm{TOV}} = 2.71\,M_\odot\)) is NOT hosted on Zenodo 12819983 or CompOSE. CompOSE's `GPPVA(NL3ωρL55)` (\(M_{\mathrm{TOV}} = 2.75\,M_\odot\)) is a different **nucleonic** EoS and is explicitly NOT substituted.

## 4. Notebook & Export Quality Gates

- **Notebook structure (`NeutronStarDemo.nb`):** 10 `"Input"` cells, 9 `"Text"` cells, 0 leaked code strings in `"Text"` cells, 0 `BoxData`/`RowBox` constructs, including both the Eq. (1) `Manipulate` explorer and the Section 7 side-by-side `M(R) <-> P(rho)` IOVM `Manipulate` explorer.
- **CSV round-trip check:** `figures/model_summary.csv` verified at 4 rows × 16 columns in Wolfram 15.0.1; `figures/iovm_summary.csv` exported alongside residual CSVs.
- **Visual figure inspection (`view_media`):** All four exported figures (`fig1_preset_mr_overlay.png`, `fig2_empirical_benchmark_residuals.png`, `fig3_parameter_manifold_3d.png`, `fig4_iovm_eos_panel.png`) inspected directly for legibility, subscripts, margins, and zero overlaps.
- **Adversarial self-review:** all checks passed.

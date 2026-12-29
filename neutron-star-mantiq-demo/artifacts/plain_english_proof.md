# Plain-English Proof Companion — Universal Mass-Radius Relation Eq. (1)

**Primary Source:** D. D. Ofengeim, P. S. Shternin, and T. Piran, *A three-parameter characterization of neutron stars' mass-radius relation and equation of state*, Physical Review D **110**, 103046 (2024), arXiv:2404.17647v2.

## 1. Setup, Notation, and Domains

Let \(M\) denote neutron-star gravitational mass in solar masses (\(M_\odot = 1.988 \times 10^{33}\,\mathrm{g}\)) and \(R\) denote stellar radius in kilometers (\(\mathrm{km}\)). Fix three EoS-specific physical parameters:

- \(M_{\mathrm{TOV}} > 0\): maximum gravitational mass along the stable nonrotating branch (\(M_\odot\)),
- \(R_{\mathrm{TOV}} > 0\): radius at maximum mass (\(\mathrm{km}\)),
- \(q \equiv r_{1/2} \equiv R_{1/2} / R_{\mathrm{TOV}} > 0\): dimensionless ratio of the half-maximum-mass radius \(R_{1/2} = R(M_{\mathrm{TOV}}/2)\) to \(R_{\mathrm{TOV}}\),

together with the fixed universal fit constant \(a = 0.492 = \frac{492}{1000} = \frac{123}{250}\).

Define the dimensionless mass deficit \(x\) and square-root coordinate \(u\):
\[
x(M) \equiv 1 - \frac{M}{M_{\mathrm{TOV}}}, \qquad u(M) \equiv \sqrt{x(M)} = \sqrt{1 - \frac{M}{M_{\mathrm{TOV}}}}. \tag{1}
\]

**Domains (explicitly separated):**
1. **Mathematical real-valued domain:** \(x \ge 0 \iff M \le M_{\mathrm{TOV}}\) (and \(0 \le u \le 1\) for nonnegative masses \(0 \le M \le M_{\mathrm{TOV}}\)). For \(M > M_{\mathrm{TOV}}\), \(x < 0\) and \(\sqrt{x}\) becomes purely imaginary.
2. **Paper scientific validity domain:** \(1\,M_\odot \le M \le M_{\mathrm{TOV}}\). Below \(1\,M_\odot\), neutron-star crust physics introduces additional degrees of freedom outside Eq. (1). For `BFH(QHC19-A)`, \(M_{\mathrm{TOV}} = 1.93\,M_\odot\) so \(M_{\mathrm{TOV}}/2 = 0.965\,M_\odot < 1\,M_\odot\); its half-mass identity remains mathematically exact while all scientific plots stop strictly at \(M = 1\,M_\odot\).

Eq. (1) of Ofengeim et al. (2024) reads:
\[
R(M) = R_{\mathrm{TOV}}\,P_q(u), \qquad P_q(u) \equiv 1 + c_1(q)\,u + c_2(q)\,u^2, \tag{2}
\]
where
\[
c_1(q) = 2(\sqrt{2}-1)q - a, \qquad c_2(q) = 2(\sqrt{2}-1)q - 2 + a\sqrt{2}. \tag{3}
\]

## 2. Exact Boundary Identities

### Proposition 1 (TOV Endpoint Identity — `CLAIM-01`)
At \(M = M_{\mathrm{TOV}}\) (for any \(M_{\mathrm{TOV}} \ne 0\)), \(x = 1 - 1 = 0\) and \(u = 0\). Substituting \(u = 0\) into Eq. (2) gives \(P_q(0) = 1\), hence
\[
R(M_{\mathrm{TOV}}) = R_{\mathrm{TOV}}. \tag{4}
\]
*Verified by:* Lean 4 theorem `tov_boundary_identity` (`FORMALLY PROVED`) and Wolfram `VerifySymbolicIdentities[]` (`SYMBOLICALLY VALIDATED`).

### Proposition 2 (Half-Mass Identity and Parameter-\(a\) Cancellation — `CLAIM-02`, `CLAIM-03`)
At \(M = M_{\mathrm{TOV}}/2\), we have \(x = 1/2\) and \(u = \sqrt{1/2} = \sqrt{2}/2\). Rewriting Eq. (2) by grouping the \(q\)-dependent and \(a\)-dependent terms yields the exact affine decomposition:
\[
P_q(u) = (1 - 2u^2) + 2(\sqrt{2}-1)q\,u(1+u) + a\,u(\sqrt{2}u - 1). \tag{5}
\]
Evaluate each term of Eq. (5) at \(u = \sqrt{2}/2\) (so \(u^2 = 1/2\) and \(\sqrt{2}u = 1\)):
1. The constant term vanishes: \(1 - 2(1/2) = 0\).
2. The \(a\)-dependent term vanishes identically for **every** \(a \in \mathbb{R}\): \(a\,(\sqrt{2}/2)(1 - 1) = 0\).
3. The \(q\)-dependent term simplifies using \((\sqrt{2}-1)\sqrt{2} = 2 - \sqrt{2}\):
\[
2(\sqrt{2}-1)q\,\frac{\sqrt{2}}{2}\left(1 + \frac{\sqrt{2}}{2}\right) = (2 - \sqrt{2})\left(1 + \frac{\sqrt{2}}{2}\right)q = \left(2 + \sqrt{2} - \sqrt{2} - 1\right)q = q. \tag{6}
\]
Therefore \(R(M_{\mathrm{TOV}}/2) = q\,R_{\mathrm{TOV}} = R_{1/2}\), independently of the empirical constant \(a\).
*Verified by:* Lean 4 theorems `half_mass_identity_general_a`, `affine_decomposition_P`, and `parameter_a_cancellation_at_half_mass` (`FORMALLY PROVED`).

## 3. Monotonicity, Scaling, Positivity, and Turning Point

### Proposition 3 (Strict Monotonicity in \(q\) — `CLAIM-04`)
For \(M_{\mathrm{TOV}} > 0\), \(R_{\mathrm{TOV}} > 0\), and \(M < M_{\mathrm{TOV}}\), we have \(x > 0\) and \(u = \sqrt{x} > 0\). Since \(\sqrt{2} > 1\), Eq. (5) gives
\[
\frac{\partial R}{\partial q} = 2(\sqrt{2}-1)\,R_{\mathrm{TOV}}\,u(1+u) > 0. \tag{7}
\]
Increasing \(r_{1/2}\) strictly increases \(R(M)\) at every mass strictly below \(M_{\mathrm{TOV}}\).
*Verified by:* Lean 4 theorem `strict_mono_in_q` (`FORMALLY PROVED`).

### Proposition 4 (Global Positivity on \([0, M_{\mathrm{TOV}}]\) for \(q \ge 1\) — `CLAIM-06`)
Every realistic neutron-star EoS in Table A1 satisfies \(q = R_{1/2}/R_{\mathrm{TOV}} \ge 1\). For \(u \in [0, 1]\) and \(q \ge 1\), monotonicity in \(q\) gives \(P_q(u) \ge P_1(u)\). Using the rational bounds \(1.41 < \sqrt{2} < 1.42\) and \(a = 492/1000\):
\[
c_1(1) = 2(\sqrt{2}-1) - 0.492 > 0.328 > 0, \qquad c_2(1) = 2(\sqrt{2}-1) - 2 + 0.492\sqrt{2} > -0.487 > -\tfrac{1}{2}. \tag{8}
\]
Because \(u \ge 0\) and \(u^2 \le 1\),
\[
P_q(u) \ge P_1(u) = 1 + c_1(1)u + c_2(1)u^2 > 1 + 0 - \tfrac{1}{2}(1) = \tfrac{1}{2} > 0. \tag{9}
\]
Hence \(R(M) > \tfrac{1}{2} R_{\mathrm{TOV}} > 0\) throughout \([0, M_{\mathrm{TOV}}]\) whenever \(q \ge 1\).
*Verified by:* Lean 4 theorems `dimensionless_positivity_q_ge_one` and `physical_domain_positivity` (`FORMALLY PROVED`).

### Proposition 5 (Turning Point & Horizontal Tangent at \(M_{\mathrm{TOV}}\) — `CLAIM-07`)
Differentiating Eq. (2) with respect to \(M\) for \(M < M_{\mathrm{TOV}}\) via \(du/dM = -1/(2 M_{\mathrm{TOV}} u)\):
\[
\frac{dR}{dM} = -\frac{R_{\mathrm{TOV}}}{M_{\mathrm{TOV}}}\left(\frac{c_1(q)}{2\sqrt{1 - M/M_{\mathrm{TOV}}}} + c_2(q)\right). \tag{10}
\]
Whenever \(c_1(q) > 0\) (true for all \(q > a/[2(\sqrt{2}-1)] \approx 0.5939\), hence all \(q \ge 1\)), \(\lim_{M \to M_{\mathrm{TOV}}^-} dR/dM = -\infty\). In the \((R, M)\) plane this corresponds to \(dM/dR \to 0^-\), reproducing the horizontal tangent at the TOV maximum-mass point. Completing the square in Eq. (2) for \(c_2(q) \ne 0\) gives
\[
P_q(u) = P_q(u_*) + c_2(q)(u - u_*)^2, \qquad u_* = -\frac{c_1(q)}{2 c_2(q)}, \tag{11}
\]
proving that when \(c_2(q) < 0\), \(u_*\) is the unique global maximizer of \(P_q(u)\).
*Verified by:* Lean 4 theorems `quadratic_turning_point_identity`, `turning_point_unique_maximizer` (`FORMALLY PROVED`); limit verified in Wolfram `proof_audit.wls` (`SYMBOLICALLY VALIDATED`).

## 4. Upstream Source Audit (`unicorrns`)

Read-only inspection of the authors' companion Python package `pshternin/unicorrns` (`unicorrns/unicorn.py`) confirmed two facts:
1. `MR(m, rho)` uses \(a_{\mathrm{py}} = -0.492\) with opposite signs on the \(a\) terms; Lean 4 theorem `unicorrns_sign_equivalence` proves it is algebraically identical to Eq. (1).
2. An unrelated indexing bug exists in `unicorn.py`'s `MR_sample()` function: `maxMtov = np.max(flatchain[:, 0])` reads column 0 (\(P_{\mathrm{TOV}}\)) instead of column 3 (\(M_{\mathrm{TOV}}\)). Our project does not execute `unicorrns`; we report this observation transparently in `exports/audit_report.txt`.

## 5. Numeric Verification Table (Wolfram 15.0.1)

| EoS Preset (Table A1) | \(M_{\mathrm{TOV}}\) [\(M_\odot\)] | \(R_{\mathrm{TOV}}\) [km] | \(R_{1/2}\) [km] | \(q = r_{1/2}\) | Eq. (1) \(R(1.4\,M_\odot)\) [km] | CompOSE Exact \(R(1.4)\) [km] | CompOSE rRMS / Max [%] (Full-Prec) | Paper Table A1 rRMS / Max [%] |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `PCPFDDG(BSk24)` (Nucleonic) | 2.28 | 11.07 | 12.51 | 1.1301 | 12.5525 | 12.5903 | 0.164 / 0.302 (\(N=139\)) | 0.12 / 0.19 |
| `OGHF(NL3ωρ)` (Hyperonic) | 2.71 | 12.94 | 13.69 | 1.0580 | 13.7230 | N/A (Ref. [72] private) | N/A | 0.090 / 0.22 (reported) |
| `BFH(QHC19-A)` (Hybrid) | 1.93 | 10.23 | 11.49 | 1.1232 | 11.5306 | 11.5626 | 0.370 / 0.557 (\(N=99\)) | 0.32 / 0.59 |

## 6. Semi-Analytic Inverse OV Mapping Proofs — Eqs. (2)–(4) (`CLAIM-12` – `CLAIM-18`)

Define dimensionless central pressure \(\tilde{P} = P_{\mathrm{TOV}}/(\rho_0 c^2) > 0\), central density \(\tilde{\rho} = \rho_{\mathrm{TOV}}/\rho_0 > 0\), and density ratio \(t = \rho/\rho_{\mathrm{TOV}} \in (0, 1]\). Under PRD Table 1, each correlation \(f_i(\tilde{P}, \tilde{\rho}) = c_i \tilde{P}^{a_i}\tilde{\rho}^{b_i} + d_i\) has \(c_i > 0, d_i > 0\), guaranteeing \(f_i > d_i > 0\) globally (`corrF_pos`, `corrF_gt_zero`).

### Proposition 6 (Exact \(\gamma\) Cancellation & Compactness Ratio — `CLAIM-13`, `CLAIM-14`)
From Eq. (2c), \(\zeta = \sqrt{\tilde{P}/\tilde{\rho}}\,(f_c/f_R)\), so Eq. (3)'s exponent satisfies
\[
\gamma = \zeta^2 \frac{\tilde{\rho}}{\tilde{P}} = \left(\frac{\tilde{P}}{\tilde{\rho}}\cdot\frac{f_c^2}{f_R^2}\right)\frac{\tilde{\rho}}{\tilde{P}} = \left(\frac{f_c}{f_R}\right)^2. \tag{12}
\]
Dividing Eq. (2a) by Eq. (2b) yields the dimensionless compactness relation \((M_{\mathrm{TOV}}/M_J)/(R_{\mathrm{TOV}}/R_J) = (\tilde{P}/\tilde{\rho})(f_R/f_M)\). Both are proved in Lean 4 (`gamma_eq_fc_over_fR_sq`, `compactness_ratio_identity`).

### Proposition 7 (Boundary Matching & Exact Central Sound-Speed Slope — `CLAIM-15`, `CLAIM-16`, `CLAIM-17`)
Let \(g(t) = P_{\mathrm{(high)}}(t\rho_{\mathrm{TOV}})/P_{\mathrm{TOV}} = t^{\gamma - a_0}/D(t)\) where \(D(t) = 1 + a_0(1-t) + (b_0 + b_1\zeta)(1-t)^p\) with \(p = 2.98 > 1\). At \(t = 1\), \(D(1) = 1\) and \(g(1) = 1\), hence \(P_{\mathrm{(high)}}(\rho_{\mathrm{TOV}}) = P(\rho_{\mathrm{TOV}}) = P_{\mathrm{TOV}}\) (`eq3_boundary_at_rho_tov`, `eq4_boundary_at_rho_tov`). Because \(p > 1\), \(\frac{d}{dt}(1-t)^p\big|_{t=1} = 0\), so \(D'(1) = -a_0\). Applying the quotient rule at \(t = 1\):
\[
g'(1) = \frac{(\gamma - a_0)\cdot 1 - 1\cdot(-a_0)}{1^2} = \gamma. \tag{13}
\]
Thus \(a_0\) cancels identically at \(\rho = \rho_{\mathrm{TOV}}\), enforcing \(\left.\frac{dP_{\mathrm{(high)}}}{d\rho}\right|_{\rho_{\mathrm{TOV}}} = \gamma\frac{P_{\mathrm{TOV}}}{\rho_{\mathrm{TOV}}} = c_{s,\mathrm{TOV}}^2\) (`eq3_central_slope_equals_gamma`).

### Proposition 8 (Low-Density Suppression in Eq. (4) — `CLAIM-18`)
For PRD Eq. (4) constants \(u_0 = -61.2, u_1 = 81.9, u_2 = -27.2, v = 1.33\), the polynomial \(Q(q) = u_0 + u_1 q + u_2 q^2\) has roots \(q_\pm = (81.9 \pm \sqrt{49.05})/54.4 \approx \{1.3768, 1.6343\}\), so \(Q(q) < 0\) for all \(q \le 1.37\) (`eq4_polyQ_neg_realistic`). Since \(e^{-v\rho} > e^{-v\rho_{\mathrm{TOV}}}\) whenever \(\rho < \rho_{\mathrm{TOV}}\), the exponential factor lies strictly in \((0, 1)\), giving \(P(\rho) < P_{\mathrm{(high)}}(\rho)\) (`eq4_strict_suppression_below_rho_tov`).

## 7. Executable Verification Block

```wolfram
Get["src/NeutronStarDemo.wl"];
VerifySymbolicIdentities[]
VerifyIOVMSymbolicIdentities[]
(* All 9 Eq. (1) checks + all 7 Eqs. (2)-(4) checks return True *)
```

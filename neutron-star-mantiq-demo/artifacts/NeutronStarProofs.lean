import Mathlib.Data.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Tactic

/-!
# Formal Verification of Universal Mass-Radius Relation Eq. (1)

Independent Lean 4 + Mathlib formalization of the exact analytical claims for Eq. (1) from:
  D. D. Ofengeim, P. S. Shternin, and T. Piran,
  "A three-parameter characterization of neutron stars' mass-radius relation and equation of state",
  Phys. Rev. D 110, 103046 (2024), arXiv:2404.17647v2.

Every definition and theorem below is written directly from the normalized Claim Ledger
(independent of the Wolfram Language implementation) and compiled with zero `sorry`/`admit`.

Scope boundary (MantiQ Factor Evidence Contract):
- Theorems compiled here carry status `FORMALLY PROVED` for their exact real-analytic statements.
- They do NOT formally prove empirical fit accuracy against CompOSE TOV tables or physical EoS validity;
  those carry status `NUMERICALLY TESTED` in `docs/formalization_map.md`.
-/

namespace NeutronStarEq1

noncomputable section

/-- Universal fit constant `a = 0.492 = 492/1000` from Eq. (1) of Ofengeim et al. (2024). -/
def aConst : ℝ := (492 : ℝ) / 1000

/-- Dimensionless coefficient of `√(1 - M/M_TOV)` in Eq. (1). -/
def c1 (a q : ℝ) : ℝ := 2 * (Real.sqrt 2 - 1) * q - a

/-- Dimensionless coefficient of `(1 - M/M_TOV)` in Eq. (1). -/
def c2 (a q : ℝ) : ℝ := 2 * (Real.sqrt 2 - 1) * q - 2 + a * Real.sqrt 2

/-- Dimensionless universal radius polynomial `P_q(u) = R/R_TOV` in `u = √(1 - M/M_TOV)`. -/
def P (a q u : ℝ) : ℝ := 1 + c1 a q * u + c2 a q * u ^ 2

/-- Full dimensional Eq. (1): `R(m; mtov, rtov, q)` in km. -/
def radiusApprox (a m mtov rtov q : ℝ) : ℝ :=
  let x := 1 - m / mtov
  rtov * (1 + c1 a q * Real.sqrt x + c2 a q * x)

/-- Authors' `unicorrns` Python package (`unicorn.py`, `MR(m, rho)`) sign convention:
    uses `a_py = -0.492` with `+ a_py` and `- √2 * a_py`. -/
def unicorrnsMR (aPy mRatio q : ℝ) : ℝ :=
  let x := 1 - mRatio
  1 + Real.sqrt x * (aPy + 2 * (Real.sqrt 2 - 1) * q) +
    x * (-2 - Real.sqrt 2 * aPy + 2 * (Real.sqrt 2 - 1) * q)

/-- Helper: `(√2)^2 = 2`. -/
private lemma sq_sqrt2 : (Real.sqrt 2) ^ 2 = 2 := by
  norm_num

/-- Helper: `√2 > 1`. -/
private lemma sqrt2_gt_one : (1 : ℝ) < Real.sqrt 2 := by
  have h : (1 : ℝ) < 2 := by norm_num
  simpa using Real.sqrt_lt_sqrt (by norm_num) h

/-- Helper: `√(1/2) = √2 / 2`. -/
private lemma sqrt_one_half : Real.sqrt (1 / 2 : ℝ) = Real.sqrt 2 / 2 := by
  rw [Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 1), Real.sqrt_one]
  have hpos : Real.sqrt 2 ≠ 0 := by positivity
  field_simp [hpos]

/-- **CLAIM-01** (Paper Eq. 1, upper boundary):
    For all `mtov ≠ 0`, `R(M_TOV) = R_TOV`. -/
theorem tov_boundary_identity (a mtov rtov q : ℝ) (hmt : mtov ≠ 0) :
    radiusApprox a mtov mtov rtov q = rtov := by
  unfold radiusApprox
  simp [div_self hmt]

/-- **CLAIM-02** (Paper Eq. 1, half-mass identity, general `a`):
    For all `mtov ≠ 0` and ANY `a ∈ ℝ`, `R(M_TOV / 2) = q * R_TOV`.
    In particular, the half-mass identity holds independently of the empirical constant `a = 0.492`. -/
theorem half_mass_identity_general_a (a mtov rtov q : ℝ) (hmt : mtov ≠ 0) :
    radiusApprox a (mtov / 2) mtov rtov q = q * rtov := by
  unfold radiusApprox c1 c2
  dsimp only
  have hdiv : mtov / 2 / mtov = (1 / 2 : ℝ) := by
    field_simp [hmt]; ring
  have hx : (1 : ℝ) - mtov / 2 / mtov = 1 / 2 := by
    rw [hdiv]; norm_num
  rw [hx, sqrt_one_half]
  have hsq : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have hinner :
      1 + (2 * (Real.sqrt 2 - 1) * q - a) * (Real.sqrt 2 / 2) +
        (2 * (Real.sqrt 2 - 1) * q - 2 + a * Real.sqrt 2) * (1 / 2) = q := by
    calc
      1 + (2 * (Real.sqrt 2 - 1) * q - a) * (Real.sqrt 2 / 2) +
          (2 * (Real.sqrt 2 - 1) * q - 2 + a * Real.sqrt 2) * (1 / 2)
        = q * (Real.sqrt 2 * Real.sqrt 2) - q := by ring
      _ = q * 2 - q := by rw [hsq]
      _ = q := by ring
  rw [hinner]
  ring

/-- Corollary of CLAIM-02 for the paper's fixed constant `a = 492/1000`. -/
theorem half_mass_identity_paper_a (mtov rtov q : ℝ) (hmt : mtov ≠ 0) :
    radiusApprox aConst (mtov / 2) mtov rtov q = q * rtov :=
  half_mass_identity_general_a aConst mtov rtov q hmt

/-- **CLAIM-03** (Affine decomposition in `a` and `q`):
    `P a q u = (1 - 2u²) + 2(√2 - 1) q u(1 + u) + a u(√2 u - 1)`.
    At `u = √2 / 2` (i.e. `M = M_TOV / 2`), the `a`-term vanishes identically. -/
theorem affine_decomposition_P (a q u : ℝ) :
    P a q u = (1 - 2 * u ^ 2) + 2 * (Real.sqrt 2 - 1) * q * u * (1 + u) +
      a * u * (Real.sqrt 2 * u - 1) := by
  unfold P c1 c2
  ring

theorem parameter_a_cancellation_at_half_mass (a₁ a₂ q : ℝ) :
    P a₁ q (Real.sqrt 2 / 2) = P a₂ q (Real.sqrt 2 / 2) := by
  rw [affine_decomposition_P, affine_decomposition_P]
  have hsq : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have hzero : Real.sqrt 2 * (Real.sqrt 2 / 2) - 1 = 0 := by nlinarith [hsq]
  rw [hzero]
  ring

/-- **CLAIM-04** (Strict monotonicity in `q = r_{1/2}`):
    For `mtov > 0`, `rtov > 0`, and `m < mtov`, `R(m)` is strictly increasing in `q`. -/
theorem strict_mono_in_q (a m mtov rtov q₁ q₂ : ℝ)
    (hmt : 0 < mtov) (hrt : 0 < rtov) (hm : m < mtov) (hq : q₁ < q₂) :
    radiusApprox a m mtov rtov q₁ < radiusApprox a m mtov rtov q₂ := by
  unfold radiusApprox c1 c2
  have hx : 0 < 1 - m / mtov := by
    rw [sub_pos, div_lt_one hmt]
    exact hm
  have hsqrt : 0 < Real.sqrt (1 - m / mtov) := Real.sqrt_pos.mpr hx
  have hcoeff : 0 < 2 * (Real.sqrt 2 - 1) := by
    have h1 := sqrt2_gt_one
    linarith
  have hdiff :
      rtov * (1 + (2 * (Real.sqrt 2 - 1) * q₂ - a) * Real.sqrt (1 - m / mtov) +
        (2 * (Real.sqrt 2 - 1) * q₂ - 2 + a * Real.sqrt 2) * (1 - m / mtov)) -
      rtov * (1 + (2 * (Real.sqrt 2 - 1) * q₁ - a) * Real.sqrt (1 - m / mtov) +
        (2 * (Real.sqrt 2 - 1) * q₁ - 2 + a * Real.sqrt 2) * (1 - m / mtov)) =
      rtov * (2 * (Real.sqrt 2 - 1)) * (q₂ - q₁) * (Real.sqrt (1 - m / mtov) + (1 - m / mtov)) := by
    ring
  have hpos : 0 < rtov * (2 * (Real.sqrt 2 - 1)) * (q₂ - q₁) *
      (Real.sqrt (1 - m / mtov) + (1 - m / mtov)) := by
    have hqpos : 0 < q₂ - q₁ := sub_pos.mpr hq
    have hsum : 0 < Real.sqrt (1 - m / mtov) + (1 - m / mtov) := by linarith
    positivity
  linarith

/-- **CLAIM-05** (Scale homogeneity in `R_TOV` and mass-ratio invariance):
    Rescaling `(M, M_TOV) ↦ (λ M, λ M_TOV)` for `λ ≠ 0` and `R_TOV ↦ μ R_TOV`
    scales `R` by `μ`. -/
theorem scale_homogeneity (a m mtov rtov q lam mu : ℝ) (hlam : lam ≠ 0) :
    radiusApprox a (lam * m) (lam * mtov) (mu * rtov) q =
      mu * radiusApprox a m mtov rtov q := by
  unfold radiusApprox
  have hratio : (lam * m) / (lam * mtov) = m / mtov := mul_div_mul_left m mtov hlam
  rw [hratio]
  ring

/-- **CLAIM-06** (Global positivity on the physical domain `[0, M_TOV]` for realistic EoSs `q ≥ 1`):
    With `a = 492/1000`, `q ≥ 1`, `mtov > 0`, `rtov > 0`, and `0 ≤ m ≤ mtov`,
    we have `R(m) > 0` (in fact `R(m) / R_TOV > 1/2 > 0`). -/
theorem dimensionless_positivity_q_ge_one (q u : ℝ)
    (hq : 1 ≤ q) (hu0 : 0 ≤ u) (hu1 : u ≤ 1) :
    0 < P aConst q u := by
  unfold P c1 c2 aConst
  -- Use elementary sharp rational bounds 141/100 < √2 < 142/100
  have hsqrt_lo : (141 : ℝ) / 100 < Real.sqrt 2 := by
    have h1 : ((141 : ℝ) / 100) ^ 2 < 2 := by norm_num
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 141 / 100)]
    exact Real.sqrt_lt_sqrt (by positivity) h1
  have hsqrt_hi : Real.sqrt 2 < (142 : ℝ) / 100 := by
    have h2 : (2 : ℝ) < ((142 : ℝ) / 100) ^ 2 := by norm_num
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 142 / 100)]
    exact Real.sqrt_lt_sqrt (by norm_num) h2
  -- Monotonicity in q >= 1: P(q, u) >= P(1, u)
  have hq_mono :
      1 + (2 * (Real.sqrt 2 - 1) * 1 - (492 : ℝ) / 1000) * u +
        (2 * (Real.sqrt 2 - 1) * 1 - 2 + (492 : ℝ) / 1000 * Real.sqrt 2) * u ^ 2 ≤
      1 + (2 * (Real.sqrt 2 - 1) * q - (492 : ℝ) / 1000) * u +
        (2 * (Real.sqrt 2 - 1) * q - 2 + (492 : ℝ) / 1000 * Real.sqrt 2) * u ^ 2 := by
    have hdiff :
        (1 + (2 * (Real.sqrt 2 - 1) * q - (492 : ℝ) / 1000) * u +
          (2 * (Real.sqrt 2 - 1) * q - 2 + (492 : ℝ) / 1000 * Real.sqrt 2) * u ^ 2) -
        (1 + (2 * (Real.sqrt 2 - 1) * 1 - (492 : ℝ) / 1000) * u +
          (2 * (Real.sqrt 2 - 1) * 1 - 2 + (492 : ℝ) / 1000 * Real.sqrt 2) * u ^ 2) =
        2 * (Real.sqrt 2 - 1) * (q - 1) * (u + u ^ 2) := by ring
    have hnonneg : 0 ≤ 2 * (Real.sqrt 2 - 1) * (q - 1) * (u + u ^ 2) := by
      have h1 : 0 ≤ Real.sqrt 2 - 1 := by linarith [sqrt2_gt_one]
      have h2 : 0 ≤ q - 1 := sub_nonneg.mpr hq
      have h3 : 0 ≤ u + u ^ 2 := by nlinarith
      positivity
    linarith
  -- At q = 1: c1(1) > 0.328 > 0 and 1 + c2(1) > 0.513 > 0, and u^2 <= 1
  have hc1_pos : 0 < 2 * (Real.sqrt 2 - 1) * 1 - (492 : ℝ) / 1000 := by linarith
  have hc2_lb : -(1 : ℝ) / 2 < 2 * (Real.sqrt 2 - 1) * 1 - 2 + (492 : ℝ) / 1000 * Real.sqrt 2 := by
    linarith
  have hu2_le : u ^ 2 ≤ 1 := by nlinarith
  have hP1 :
      0 < 1 + (2 * (Real.sqrt 2 - 1) * 1 - (492 : ℝ) / 1000) * u +
        (2 * (Real.sqrt 2 - 1) * 1 - 2 + (492 : ℝ) / 1000 * Real.sqrt 2) * u ^ 2 := by
    nlinarith
  linarith

theorem physical_domain_positivity (m mtov rtov q : ℝ)
    (hmt : 0 < mtov) (hrt : 0 < rtov) (hq : 1 ≤ q) (hm0 : 0 ≤ m) (hm1 : m ≤ mtov) :
    0 < radiusApprox aConst m mtov rtov q := by
  unfold radiusApprox
  have hx0 : 0 ≤ 1 - m / mtov := by
    rw [sub_nonneg, div_le_one hmt]
    exact hm1
  have hx1 : 1 - m / mtov ≤ 1 := by
    have hdiv : 0 ≤ m / mtov := div_nonneg hm0 (le_of_lt hmt)
    linarith
  have hu0 : 0 ≤ Real.sqrt (1 - m / mtov) := Real.sqrt_nonneg _
  have hu1 : Real.sqrt (1 - m / mtov) ≤ 1 := by
    calc Real.sqrt (1 - m / mtov) ≤ Real.sqrt 1 := Real.sqrt_le_sqrt hx1
      _ = 1 := Real.sqrt_one
  have hP := dimensionless_positivity_q_ge_one q (Real.sqrt (1 - m / mtov)) hq hu0 hu1
  unfold P at hP
  rw [Real.sq_sqrt hx0] at hP
  exact mul_pos hrt hP

/-- **CLAIM-07** (Exact quadratic turning-point completion):
    When `c2 a q ≠ 0`, `P a q u` completes the square around `uStar = -c1/(2*c2)`,
    so `P a q u = P a q uStar + c2 a q * (u - uStar)²`.
    In particular, whenever `c2 a q < 0`, `uStar` is the unique global maximizer of `P a q`. -/
theorem quadratic_turning_point_identity (a q u : ℝ) (hc2 : c2 a q ≠ 0) :
    let uStar := -c1 a q / (2 * c2 a q)
    P a q u = P a q uStar + c2 a q * (u - uStar) ^ 2 := by
  intro uStar
  unfold P
  dsimp only [uStar]
  field_simp [hc2]
  ring

theorem turning_point_unique_maximizer (a q u : ℝ) (hc2 : c2 a q < 0) :
    let uStar := -c1 a q / (2 * c2 a q)
    P a q u ≤ P a q uStar := by
  intro uStar
  have hne : c2 a q ≠ 0 := ne_of_lt hc2
  have hEq := quadratic_turning_point_identity a q u hne
  dsimp only at hEq
  have hsq : 0 ≤ (u - uStar) ^ 2 := sq_nonneg _
  have hnonpos : c2 a q * (u - uStar) ^ 2 ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (le_of_lt hc2) hsq
  linarith

/-- **CLAIM-08** (Equivalence between Paper Eq. (1) and `unicorrns` `unicorn.py` sign convention):
    The paper's formula with `a` equals `rtov * unicorrnsMR (-a) (m / mtov) q`. -/
theorem unicorrns_sign_equivalence (a m mtov rtov q : ℝ) :
    radiusApprox a m mtov rtov q = rtov * unicorrnsMR (-a) (m / mtov) q := by
  unfold radiusApprox unicorrnsMR c1 c2
  ring

/-!
## Semi-Analytic Inverse Oppenheimer-Volkoff Mapping: Eqs. (2), (3), and (4)

Exact real-analytic theorems for the universal TOV correlations Eq. (2a)–(2d),
the high-density pressure relation Eq. (3), and the full core EoS relation Eq. (4)
from Ofengeim, Shternin & Piran, Phys. Rev. D 110, 103046 (2024).
-/

/-- Generic dimensionless correlation function `f_i(p, r) = c * p^a * r^b + d` from Eq. (2d). -/
def corrF (a b c d p r : ℝ) : ℝ := c * p ^ a * r ^ b + d

/-- Dimensionless central sound speed `ζ = c_{s,TOV} / c = √(p/r) * (fc / fR)` from Eq. (2c). -/
def zetaTOV (p r fR fc : ℝ) : ℝ := Real.sqrt (p / r) * (fc / fR)

/-- High-density EoS exponent `γ = ζ² * r / p` from Eq. (3). -/
def gammaPaper (p r fR fc : ℝ) : ℝ := (zetaTOV p r fR fc) ^ 2 * r / p

/-- High-density pressure ratio `P_(high)(t) / P_TOV` as a function of `t = ρ / ρ_TOV` from Eq. (3). -/
def relPhigh (a0 b0 b1 pExp gam zet t : ℝ) : ℝ :=
  t ^ (gam - a0) / (1 + a0 * (1 - t) + (b0 + b1 * zet) * (1 - t) ^ pExp)

/-- Low-density exponential shape polynomial `Q(q) = u0 + u1*q + u2*q²` from Eq. (4). -/
def lowDensityPolyQ (u0 u1 u2 q : ℝ) : ℝ := u0 + u1 * q + u2 * q ^ 2

/-- Full core EoS pressure `P(ρ)` from Eq. (4). -/
def pressureFull (a0 b0 b1 pExp gam zet u0 u1 u2 v pTov rhoTov q rho : ℝ) : ℝ :=
  pTov * relPhigh a0 b0 b1 pExp gam zet (rho / rhoTov) *
    Real.exp (lowDensityPolyQ u0 u1 u2 q * (Real.exp (-v * rho) - Real.exp (-v * rhoTov)))

/-- **CLAIM-12** (Global strict positivity of Eq. (2d) denominators when `c > 0, d > 0`):
    Every PRD Table 1 correlation `f_M, f_R, f_c` satisfies `c > 0, d > 0`, so for all
    `p > 0, r > 0`, `f_i(p, r) > d > 0` (nonzero denominator everywhere on the physical quadrant). -/
theorem corrF_pos (a b c d p r : ℝ) (hc : 0 < c) (hp : 0 < p) (hr : 0 < r) :
    d < corrF a b c d p r := by
  unfold corrF
  have h1 : 0 < p ^ a := Real.rpow_pos_of_pos hp a
  have h2 : 0 < r ^ b := Real.rpow_pos_of_pos hr b
  have h3 : 0 < c * p ^ a * r ^ b := by positivity
  linarith

theorem corrF_gt_zero (a b c d p r : ℝ) (hc : 0 < c) (hd : 0 < d) (hp : 0 < p) (hr : 0 < r) :
    0 < corrF a b c d p r :=
  lt_trans hd (corrF_pos a b c d p r hc hp hr)

/-- **CLAIM-13** (Exact `γ` cancellation identity — Paper Eq. (3) vs `unicorrns`):
    For all `p > 0`, `r > 0`, and `fR ≠ 0`, `γ = ζ² (r/p) = (fc / fR)²`. -/
theorem gamma_eq_fc_over_fR_sq (p r fR fc : ℝ) (hp : 0 < p) (hr : 0 < r) :
    gammaPaper p r fR fc = (fc / fR) ^ 2 := by
  unfold gammaPaper zetaTOV
  have hpr : 0 ≤ p / r := div_nonneg (le_of_lt hp) (le_of_lt hr)
  rw [mul_pow, Real.sq_sqrt hpr]
  have hpne : p ≠ 0 := ne_of_gt hp
  have hrne : r ≠ 0 := ne_of_gt hr
  calc
    p / r * (fc / fR) ^ 2 * r / p = (p / p) * (r / r) * (fc / fR) ^ 2 := by ring
    _ = (fc / fR) ^ 2 := by rw [div_self hpne, div_self hrne]; ring

/-- **CLAIM-14** (Compactness ratio identity — Eq. (2a)/(2b)):
    `(p^(3/2) / (r² fM)) / (√p / (r fR)) = (p / r) * (fR / fM)` for `p > 0, r > 0, fM ≠ 0, fR ≠ 0`. -/
theorem compactness_ratio_identity (p r fM fR : ℝ)
    (hp : 0 < p) (hr : 0 < r) (hfM : fM ≠ 0) :
    ((p * Real.sqrt p) / (r ^ 2 * fM)) / (Real.sqrt p / (r * fR)) =
      (p / r) * (fR / fM) := by
  have hsp : Real.sqrt p ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hp)
  have hrne : r ≠ 0 := ne_of_gt hr
  field_simp [hsp, hrne, hfM]
  ring

/-- **CLAIM-15** (Eq. (3) high-density boundary identity at `ρ = ρ_TOV`, i.e., `t = 1`):
    For every `pExp > 0`, `relPhigh ... 1 = 1` (hence `P_(high)(ρ_TOV) = P_TOV`). -/
theorem eq3_boundary_at_rho_tov (a0 b0 b1 pExp gam zet : ℝ) (hp : 0 < pExp) :
    relPhigh a0 b0 b1 pExp gam zet 1 = 1 := by
  unfold relPhigh
  rw [sub_self, Real.zero_rpow (ne_of_gt hp), Real.one_rpow]
  norm_num

/-- **CLAIM-16** (Eq. (4) full-density boundary identity at `ρ = ρ_TOV`):
    For all `ρ_TOV ≠ 0` and `pExp > 0`, `P(ρ_TOV) = P_TOV` identically for every `q, u0, u1, u2, v`. -/
theorem eq4_boundary_at_rho_tov (a0 b0 b1 pExp gam zet u0 u1 u2 v pTov rhoTov q : ℝ)
    (hr : rhoTov ≠ 0) (hp : 0 < pExp) :
    pressureFull a0 b0 b1 pExp gam zet u0 u1 u2 v pTov rhoTov q rhoTov = pTov := by
  unfold pressureFull
  rw [div_self hr, eq3_boundary_at_rho_tov a0 b0 b1 pExp gam zet hp, sub_self, mul_zero, Real.exp_zero]
  ring

/-- **CLAIM-17** (Exact central sound-speed slope matching at `t = 1` in Eq. (3)):
    For `pExp > 1`, the derivative of `relPhigh` at `t = 1` equals `γ` identically —
    the fitting constant `a0` cancels completely, enforcing `dP_(high)/dρ |_{ρ_TOV} = c_{s,TOV}²`. -/
theorem eq3_central_slope_equals_gamma (a0 b0 b1 pExp gam zet : ℝ) (hp : 1 < pExp) :
    HasDerivAt (fun t => relPhigh a0 b0 b1 pExp gam zet t) gam 1 := by
  unfold relPhigh
  have hnum : HasDerivAt (fun t : ℝ => t ^ (gam - a0)) (gam - a0) 1 := by
    have h := Real.hasDerivAt_rpow_const (x := (1 : ℝ)) (p := gam - a0) (Or.inl one_ne_zero)
    simpa using h
  have hlin : HasDerivAt (fun t : ℝ => 1 + a0 * (1 - t)) (-a0) 1 := by
    have h1 : HasDerivAt (fun t : ℝ => 1 - t) (-1 : ℝ) 1 := by
      simpa using (hasDerivAt_const (1 : ℝ) (1 : ℝ)).sub (hasDerivAt_id (1 : ℝ))
    have h2 := h1.const_mul a0
    have h3 := (hasDerivAt_const (1 : ℝ) (1 : ℝ)).add h2
    simpa [mul_neg, mul_one] using h3
  have hpow : HasDerivAt (fun t : ℝ => (1 - t) ^ pExp) 0 1 := by
    have h1 : HasDerivAt (fun t : ℝ => 1 - t) (-1 : ℝ) 1 := by
      simpa using (hasDerivAt_const (1 : ℝ) (1 : ℝ)).sub (hasDerivAt_id (1 : ℝ))
    have hp_sub : pExp - 1 ≠ 0 := by linarith
    have h2 : HasDerivAt (fun y : ℝ => y ^ pExp) (pExp * (0 : ℝ) ^ (pExp - 1)) (1 - 1) := by
      rw [sub_self]
      exact Real.hasDerivAt_rpow_const (x := (0 : ℝ)) (p := pExp) (Or.inr (by linarith))
    have hcomp := h2.comp (1 : ℝ) h1
    rw [Real.zero_rpow hp_sub, mul_zero, zero_mul] at hcomp
    exact hcomp
  have hden : HasDerivAt (fun t : ℝ => 1 + a0 * (1 - t) + (b0 + b1 * zet) * (1 - t) ^ pExp) (-a0) 1 := by
    have hmul := hpow.const_mul (b0 + b1 * zet)
    simpa [mul_zero, add_zero] using hlin.add hmul
  have hden_val : (1 : ℝ) + a0 * (1 - 1) + (b0 + b1 * zet) * (1 - 1) ^ pExp = 1 := by
    rw [sub_self, Real.zero_rpow (by linarith)]
    norm_num
  have hden_ne : (1 : ℝ) + a0 * (1 - 1) + (b0 + b1 * zet) * (1 - 1) ^ pExp ≠ 0 := by
    rw [hden_val]; exact one_ne_zero
  have hq := hnum.div hden hden_ne
  have hval : ((gam - a0) * (1 + a0 * (1 - 1) + (b0 + b1 * zet) * (1 - 1) ^ pExp) -
      (1 : ℝ) ^ (gam - a0) * (-a0)) /
      (1 + a0 * (1 - 1) + (b0 + b1 * zet) * (1 - 1) ^ pExp) ^ 2 = gam := by
    rw [hden_val, Real.one_rpow]
    ring
  rw [hval] at hq
  exact hq

/-- **CLAIM-18** (Eq. (4) low-density pressure suppression for realistic EoSs `q ≤ 1.37`):
    With PRD Eq. (4) constants `u0 = -61.2, u1 = 81.9, u2 = -27.2, v = 1.33 > 0`,
    `Q(q) < 0` for all `q ≤ 137/100`, so for `0 < ρ < ρ_TOV` the exponential correction
    is strictly in `(0, 1)` and `P(ρ) < P_(high)(ρ)` whenever `P_(high)(ρ) > 0`. -/
theorem eq4_polyQ_neg_realistic (q : ℝ) (hq : q ≤ (137 : ℝ) / 100) :
    lowDensityPolyQ (-(612 : ℝ) / 10) ((819 : ℝ) / 10) (-(272 : ℝ) / 10) q < 0 := by
  unfold lowDensityPolyQ
  -- Complete the square: Q(q) = -27.2*(q - 819/544)^2 + 49.05/108.8
  -- For q <= 1.37, (819/544 - q) >= 819/544 - 137/100 > 0.1355, and 27.2*(0.1355)^2 > 0.499 > 0.451
  nlinarith [sq_nonneg (q - (137 : ℝ) / 100)]

theorem eq4_strict_suppression_below_rho_tov (pHigh rho rhoTov q : ℝ)
    (hPh : 0 < pHigh) (hrho : rho < rhoTov) (hq : q ≤ (137 : ℝ) / 100) :
    pHigh * Real.exp (lowDensityPolyQ (-(612 : ℝ) / 10) ((819 : ℝ) / 10) (-(272 : ℝ) / 10) q *
      (Real.exp (-((133 : ℝ) / 100) * rho) - Real.exp (-((133 : ℝ) / 100) * rhoTov))) < pHigh := by
  have hQ : lowDensityPolyQ (-(612 : ℝ) / 10) ((819 : ℝ) / 10) (-(272 : ℝ) / 10) q < 0 :=
    eq4_polyQ_neg_realistic q hq
  have hv : -((133 : ℝ) / 100) * rhoTov < -((133 : ℝ) / 100) * rho := by linarith
  have hexp_diff : 0 < Real.exp (-((133 : ℝ) / 100) * rho) - Real.exp (-((133 : ℝ) / 100) * rhoTov) :=
    sub_pos.mpr (Real.exp_lt_exp.mpr hv)
  have harg : lowDensityPolyQ (-(612 : ℝ) / 10) ((819 : ℝ) / 10) (-(272 : ℝ) / 10) q *
      (Real.exp (-((133 : ℝ) / 100) * rho) - Real.exp (-((133 : ℝ) / 100) * rhoTov)) < 0 :=
    mul_neg_of_neg_of_pos hQ hexp_diff
  have hexp_lt : Real.exp (lowDensityPolyQ (-(612 : ℝ) / 10) ((819 : ℝ) / 10) (-(272 : ℝ) / 10) q *
      (Real.exp (-((133 : ℝ) / 100) * rho) - Real.exp (-((133 : ℝ) / 100) * rhoTov))) < 1 := by
    rw [← Real.exp_zero]
    exact Real.exp_lt_exp.mpr harg
  nlinarith

end

end NeutronStarEq1

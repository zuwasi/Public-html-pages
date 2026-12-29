#!/usr/bin/env wolframscript
(* ::Package:: *)
(*
  proof_audit.wls
  Automated mathematical & empirical audit for Ofengeim, Shternin & Piran (2024) Eq. (1).
  Writes exports/audit_report.txt and prints summary to stdout.
*)

projectDir = DirectoryName[$InputFileName];
SetDirectory[projectDir];
If[!DirectoryQ[FileNameJoin[{projectDir, "exports"}]], CreateDirectory[FileNameJoin[{projectDir, "exports"}]]];

Get[FileNameJoin[{projectDir, "src", "NeutronStarDemo.wl"}]];

passed = 0; failed = 0; warnings = 0;
lines = {};

log[s_] := (AppendTo[lines, ToString[s]]; Print[s]);
audit[name_, test_, detail_: ""] := If[TrueQ[test],
  (passed++; log["PASS: " <> name <> If[detail =!= "", " (" <> ToString[detail] <> ")", ""]]),
  (failed++; log["FAIL: " <> name <> " -- " <> ToString[detail]])
];
warn[name_, detail_] := (warnings++; log["WARN: " <> name <> " -- " <> ToString[detail]]);

env = NeutronStarDemo`CollectEnvironmentInfo[];
log["=== NEUTRON STAR DEMO PROOF & EMPIRICAL AUDIT ==="];
log["Wolfram Version: " <> env["Version"]];
log["System: " <> env["System"] <> " (" <> env["ProcessorType"] <> ")"];
log["Timestamp (UTC): " <> env["TimestampUTC"]];
log[""];

(* 1. Symbolic checks *)
sym = NeutronStarDemo`VerifySymbolicIdentities[];
audit["Symbolic TOV boundary R(M_TOV) == R_TOV", sym["TOVBoundaryIdentity"]];
audit["Symbolic half-mass R(M_TOV/2) == q R_TOV (a=0.492)", sym["HalfMassIdentity_FixedA"]];
audit["Symbolic half-mass R(M_TOV/2) == q R_TOV (general a)", sym["HalfMassIdentity_GeneralA"]];
audit["Symbolic dR/da == 0 at M = M_TOV/2", sym["ParameterACancellationAtHalfMass"]];
audit["Algebraic equivalence with unicorrns unicorn.py sign convention", sym["UnicorrnsSignConventionEquivalent"]];
audit["Scale homogeneity R(lam*M; lam*M_TOV, mu*R_TOV, q) == mu*R", sym["ScaleHomogeneity"]];
audit["Exact derivative dR/dM formula matches symbolic D[]", sym["DerivativeFormulaExact"]];
audit["Strict monotonicity dR/dq > 0 for 0 <= M < M_TOV", sym["StrictMonotonicityInQ"]];
audit["Global positivity R(M) > 0 for all q >= 1, 0 <= M <= M_TOV", sym["GlobalPositivityForQGe1"]];

(* 2. Exact spot-checks at 4 parameter sets *)
spotParams = {
  <|"label" -> "BSk24 Table A1", "mt" -> 228/100, "rt" -> 1107/100, "rh" -> 1251/100|>,
  <|"label" -> "OGHF(NL3wr) Table A1", "mt" -> 271/100, "rt" -> 1294/100, "rh" -> 1369/100|>,
  <|"label" -> "QHC19-A Table A1", "mt" -> 193/100, "rt" -> 1023/100, "rh" -> 1149/100|>,
  <|"label" -> "Extreme soft corner q=1.0", "mt" -> 2, "rt" -> 10, "rh" -> 10|>
};

Do[
  Module[{mt = sp["mt"], rt = sp["rt"], rh = sp["rh"], q = sp["rh"]/sp["rt"], rM, rH, r14},
    rM = FullSimplify[NeutronStarDemo`RadiusApprox[mt, mt, rt, q]];
    rH = FullSimplify[NeutronStarDemo`RadiusApprox[mt/2, mt, rt, q]];
    r14 = N[NeutronStarDemo`RadiusApprox[14/10, mt, rt, q], 12];
    audit["Spot-check exact endpoints: " <> sp["label"],
      (rM === rt) && (rH === rh) && NumericQ[r14] && r14 > 0,
      "R(1.4)=" <> ToString[NumberForm[r14, {6, 4}]] <> " km"
    ];
  ],
  {sp, spotParams}
];

(* 3. Domain & boundary checks *)
audit["Real square-root domain boundary: x < 0 for M > M_TOV yields Complex",
  !FreeQ[N[NeutronStarDemo`RadiusApprox[2.30, 2.28, 11.07, 12.51/11.07]], Complex]
];
audit["Turning-point (dR/dM = 0) existence and positivity on physical domain for BSk24",
  Module[{tp = NeutronStarDemo`TurningPointMass[2.28, 12.51/11.07]},
    tp["InScientificDomain"] && (1.0 < tp["mStar"] < 2.28)
  ]
];
audit["Horizontal tangent limit dR/dM -> -Infinity as M -> M_TOV^- for q >= 1",
  Module[{lim},
    lim = Limit[NeutronStarDemo`RadiusApproxDerivativeM[m, 228/100, 1107/100, 1251/1107], m -> 228/100, Direction -> "FromBelow"];
    lim === -Infinity
  ]
];

(* 4. Paper & upstream code issue ledger checks *)
warn["QHC19-A half-mass M_TOV/2 = 0.965 M_sun < 1.0 M_sun",
  "Half-mass identity R(0.965) == 11.49 km is mathematically exact, but falls below the paper's M >= 1 M_sun scientific validity bound; plots strictly stop at M = 1 M_sun."];
warn["OGHF(NL3wr) exact tabular sequence not public",
  "Ref. [72] hyperonic NL3wr M-R table is author-private (not in Zenodo 12819983 or CompOSE); CompOSE GPPVA(NL3wrL55) is a distinct nucleonic model (M_TOV=2.75) and is NOT substituted."];
warn["Upstream unicorrns unicorn.py bug observed during read-only source inspection",
  "In pshternin/unicorrns unicorn.py MR_sample(), maxMtov=np.max(flatchain[:,0]) indexes column 0 (P_TOV) instead of column 3 (M_TOV). We do not execute unicorrns; Eq. (1) MR() itself matches the paper identically."];

(* 5. Empirical CompOSE benchmark checks *)
dataDir = FileNameJoin[{projectDir, "data"}];
bench = NeutronStarDemo`BuildBenchmarkSummary[dataDir];

bskFull = bench["BSk24"]["Residuals_CompOSEFullPrec"];
bskTab  = bench["BSk24"]["Residuals_TableA1Params"];
audit["CompOSE PCP(BSK24) exact stable branch monotonic & N=139 for M>=1",
  bench["BSk24"]["MRData"]["StableBranchMonotoneInFile"] && bskFull["SampleCount_N"] == 139,
  "M_TOV=" <> ToString[NumberForm[bskFull["MTOV_used"], {5, 4}]] <> ", R_TOV=" <> ToString[NumberForm[bskFull["RTOV_used"], {5, 3}]]
];
audit["CompOSE PCP(BSK24) full-precision rRMS < 0.25% & max < 0.35%",
  bskFull["rRMS_NativeGrid_Percent"] < 0.25 && bskFull["MaxAbsErr_NativeGrid_Percent"] < 0.35,
  "rRMS=" <> ToString[NumberForm[bskFull["rRMS_NativeGrid_Percent"], {4, 3}]] <> "%, max=" <> ToString[NumberForm[bskFull["MaxAbsErr_NativeGrid_Percent"], {4, 3}]] <> "% (Table A1: 0.12% / 0.19%)"
];
audit["CompOSE PCP(BSK24) Table A1 rounded params evaluated on common range",
  bskTab["AllFiniteAndReal"] && bskTab["rRMS_NativeGrid_Percent"] < 0.5,
  "rRMS=" <> ToString[NumberForm[bskTab["rRMS_NativeGrid_Percent"], {4, 3}]] <> "%, max=" <> ToString[NumberForm[bskTab["MaxAbsErr_NativeGrid_Percent"], {4, 3}]] <> "%"
];

qhcFull = bench["QHC19A"]["Residuals_CompOSEFullPrec"];
qhcTab  = bench["QHC19A"]["Residuals_TableA1Params"];
audit["CompOSE BFH(QHC19-A) exact stable branch monotonic & N=99 for M>=1",
  bench["QHC19A"]["MRData"]["StableBranchMonotoneInFile"] && qhcFull["SampleCount_N"] == 99,
  "M_TOV=" <> ToString[NumberForm[qhcFull["MTOV_used"], {5, 4}]] <> ", R_TOV=" <> ToString[NumberForm[qhcFull["RTOV_used"], {5, 3}]]
];
audit["CompOSE BFH(QHC19-A) full-precision rRMS < 0.45% & max < 0.65%",
  qhcFull["rRMS_NativeGrid_Percent"] < 0.45 && qhcFull["MaxAbsErr_NativeGrid_Percent"] < 0.65,
  "rRMS=" <> ToString[NumberForm[qhcFull["rRMS_NativeGrid_Percent"], {4, 3}]] <> "%, max=" <> ToString[NumberForm[qhcFull["MaxAbsErr_NativeGrid_Percent"], {4, 3}]] <> "% (Table A1: 0.32% / 0.59%)"
];
audit["CompOSE BFH(QHC19-A) Table A1 rounded params evaluated on common range",
  qhcTab["AllFiniteAndReal"] && qhcTab["rRMS_NativeGrid_Percent"] < 0.6,
  "rRMS=" <> ToString[NumberForm[qhcTab["rRMS_NativeGrid_Percent"], {4, 3}]] <> "%, max=" <> ToString[NumberForm[qhcTab["MaxAbsErr_NativeGrid_Percent"], {4, 3}]] <> "%"
];

(* 6. Zenodo RMnormal.txt provenance check *)
rmN = bench["ZenodoPosteriorRMnormal"];
audit["Zenodo 12819983 RMnormal.txt loaded cleanly",
  AssociationQ[rmN] && rmN["Rows"] > 100,
  "Rows=" <> ToString[rmN["Rows"]] <> ", M range=" <> ToString[rmN["M_range"]]
];

(* 7. Semi-analytic Inverse OV Mapping (Eqs. 2-4) symbolic & numerical checks *)
iovmSym = NeutronStarDemo`VerifyIOVMSymbolicIdentities[];
audit["Eq. (2c)-(3) gamma == (f_c/f_R)^2 identity", iovmSym["GammaEqualsFcOverFRSquared"]];
audit["Eq. (2a)/(2b) compactness ratio identity", iovmSym["CompactnessRatioIdentity"]];
audit["Eq. (3) high-density boundary P_(high)(rho_TOV) == P_TOV", iovmSym["Eq3_BoundaryAtRhoTOV"]];
audit["Eq. (4) full-density boundary P(rho_TOV) == P_TOV", iovmSym["Eq4_BoundaryAtRhoTOV"]];
audit["Eq. (3) exact central sound-speed slope dP_(high)/drho|_{rho_TOV} == c_sTOV^2 (a0 cancels)", iovmSym["Eq3_ExactCentralSoundSpeedSlope"]];
audit["Eq. (4) low-density suppression Q(q) < 0 for all q <= 1.37", iovmSym["Eq4_LowDensitySuppressionForQLe1p37"]];
audit["PRD Table 1 f_M, f_R, f_c globally positive for all P_TOV > 0, rho_TOV > 0", iovmSym["Table1_DenominatorsGloballyPositive"]];

iovmRes = NeutronStarDemo`EvaluateIOVMPresets[];
Do[
  With[{r = iovmRes[k]},
    audit["IOVM round-trip precision < 1e-10 for " <> r["PaperName"],
      TrueQ[r["IOVM_Converged"]] && r["RoundTrip_RelErr_P"] < 10^-10 && r["RoundTrip_RelErr_Rho"] < 10^-10,
      "Fwd dM=" <> ToString[NumberForm[r["Forward_Table1_ErrM_pct"], {3, 2}]] <> "%, dR=" <>
      ToString[NumberForm[r["Forward_Table1_ErrR_pct"], {3, 2}]] <> "%, IOVM dP=" <>
      ToString[NumberForm[r["IOVM_ErrP_pct"], {3, 2}]] <> "%, drho=" <>
      ToString[NumberForm[r["IOVM_ErrRho_pct"], {3, 2}]] <> "%"
    ];
  ],
  {k, {"BSk24", "NL3wr", "QHC19A"}}
];

prhoN = NeutronStarDemo`LoadZenodoPrhoPosterior[FileNameJoin[{dataDir, "Prhonormal.txt"}]];
audit["Zenodo 12819983 Prhonormal.txt loaded cleanly",
  AssociationQ[prhoN] && prhoN["Rows"] > 400,
  "Rows=" <> ToString[prhoN["Rows"]] <> ", rho range=" <> ToString[prhoN["Rho_range"]]
];

warn["PRD Table 1 vs unicorrns unicorn.py Eq. (2) f_R / f_c refit difference",
  "PRD Table 1 uses d_R = +0.357 > 0 (unconditionally positive f_R), whereas pshternin/unicorrns unicorn.py has vecR d = -0.07410. Canonical PRD Table 1 is used here and achieves smaller R_TOV error on BSk24 (-0.13% vs -0.42%) and OGHF(NL3wr) (-0.75% vs -1.32%)."];

log[""];
log["=== SUMMARY ==="];
log["Passed: " <> ToString[passed] <> " | Failed: " <> ToString[failed] <> " | Warnings: " <> ToString[warnings]];

Export[FileNameJoin[{projectDir, "exports", "audit_report.txt"}], StringRiffle[lines, "\n"], "Text"];
If[failed > 0, Exit[1], Exit[0]];

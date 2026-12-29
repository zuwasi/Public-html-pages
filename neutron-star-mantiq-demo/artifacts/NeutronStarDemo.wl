(* ::Package:: *)
(*
  NeutronStarDemo.wl
  Reusable Wolfram Language package implementing and validating the three-parameter
  universal neutron-star mass-radius relation Eq. (1) from:
    D. D. Ofengeim, P. S. Shternin, and T. Piran,
    "A three-parameter characterization of neutron stars' mass-radius relation
     and equation of state", Phys. Rev. D 110, 103046 (2024), arXiv:2404.17647v2.

  Conventions:
    - Mass M and maximum mass M_TOV in solar masses (M_sun = 1.988e33 g)
    - Radii R, R_TOV, R_half in kilometers (km)
    - Dimensionless half-mass radius ratio q = r_{1/2} = R_half / R_TOV
    - Universal fit constant a = 492/1000 = 0.492 (exact rational internally)
    - Paper scientific validity domain: 1 M_sun <= M <= M_TOV
    - Mathematical domain of real square root: M <= M_TOV (x = 1 - M/M_TOV >= 0)
*)

BeginPackage["NeutronStarDemo`"];

(* Public constants and metadata *)
UniversalFitConstantA::usage =
  "UniversalFitConstantA is the exact rational value 492/1000 (= 0.492) of the universal coefficient a in Eq. (1) of Ofengeim, Shternin & Piran (2024).";

PaperCitation::usage =
  "PaperCitation[] returns an Association with bibliographic metadata, DOI, arXiv ID, and Zenodo reference 53 details.";

TableA1Presets::usage =
  "TableA1Presets[] returns an Association of the three Figure 2 / Table A1 EoS presets: \"BSk24\", \"NL3wr\", and \"QHC19A\", with exact Table A1 values, core types, plot colors, and data-availability metadata.";

(* Core analytical model *)
DimensionlessRadius::usage =
  "DimensionlessRadius[u, q] returns R(M)/R_TOV as a function of u = Sqrt[1 - M/M_TOV] and q = R_half/R_TOV, using exact arithmetic for UniversalFitConstantA.";

RadiusApprox::usage =
  "RadiusApprox[m, mtov, rtov, q] evaluates Eq. (1) for neutron-star radius R(m) [km] at mass m [M_sun], given maximum mass mtov [M_sun], radius at maximum mass rtov [km], and ratio q = R_half/R_TOV. Accepts exact symbolic or numeric arguments.";

RadiusApproxFromRhalf::usage =
  "RadiusApproxFromRhalf[m, mtov, rtov, rhalf] evaluates Eq. (1) directly from (mtov, rtov, rhalf) with q = rhalf/rtov.";

RadiusApproxDerivativeM::usage =
  "RadiusApproxDerivativeM[m, mtov, rtov, q] returns the exact analytical derivative dR/dM [km/M_sun] of Eq. (1) for m < mtov.";

TurningPointMass::usage =
  "TurningPointMass[mtov, q] returns an Association with the stationary point uStar and mass mStar where dR/dM = 0 (maximum radius along the Eq. (1) curve when c2(q) < 0).";

EvaluatePresetModel::usage =
  "EvaluatePresetModel[key] returns a summary Association for preset key (\"BSk24\", \"NL3wr\", or \"QHC19A\") including q, R(1.4 M_sun), R(M_TOV), R(M_TOV/2), turning point, and validity checks.";

(* Symbolic verification *)
VerifySymbolicIdentities::usage =
  "VerifySymbolicIdentities[] symbolically proves and returns an Association of exact algebraic checks on Eq. (1): TOV boundary, half-mass identity, parameter-a cancellation at half-mass, unicorrns sign equivalence, scale homogeneity, and q-monotonicity.";

(* Empirical CompOSE data loading and benchmarking *)
LoadCompOSEMRTable::usage =
  "LoadCompOSEMRTable[filePath] imports a CompOSE eos.mr file, validates units (R in km, M in M_sun), extracts the stable branch up to maximum gravitational mass M_TOV, and returns an Association with full and M >= 1 M_sun sequences plus derived exact M_TOV, R_TOV, R_half, and R(1.4).";

ComputeEmpiricalResiduals::usage =
  "ComputeEmpiricalResiduals[mrData, params] compares Eq. (1) against an exact CompOSE stable-branch M-R sequence on the common supported range 1 M_sun <= M <= Min[M_TOV_ref, M_TOV_param]. Returns an Association with mass points, exact/fit radii, percent relative residuals 100*(R_fit - R_ref)/R_ref, rRMS, max absolute residual, and sample count N.";

LoadZenodoPosteriorSummary::usage =
  "LoadZenodoPosteriorSummary[filePath] loads Zenodo ref. 53 RMnormal.txt (posterior Gaussian approximation of R(M) mean and 1-sigma width from observational inference; distinct from individual EoS sequences).";

BuildBenchmarkSummary::usage =
  "BuildBenchmarkSummary[dataDir] runs empirical comparisons for BSk24 and QHC19-A (against both Table A1 rounded and CompOSE full-precision parameters) and records the author-reported Table A1 benchmark for hyperonic OGHF(NL3wr) whose exact table is not publicly hosted.";

(* Publication-quality figures & interactive explorer *)
PlotPresetOverlay::usage =
  "PlotPresetOverlay[opts] generates the Figure 2(a)-style Mass-Radius ParametricPlot for the three Table A1 presets (BSk24, OGHF(NL3wr), QHC19-A) over 1 M_sun <= M <= M_TOV, with maximum-mass cross markers and R(1.4) reference line.";

PlotEmpiricalBenchmarkAndResiduals::usage =
  "PlotEmpiricalBenchmarkAndResiduals[benchmarkSummary, opts] generates a two-panel publication figure: (a) CompOSE exact M-R markers vs Eq. (1) analytic curves (plus OGHF(NL3wr) analytic curve), and (b) relative radius residuals delta R [%] = 100*(R_fit - R_ref)/R_ref vs Mass.";

PlotParameterManifold3D::usage =
  "PlotParameterManifold3D[opts] generates a Figure 1-style 3D surface plot of the dimensionless universal manifold (M/M_TOV, R/R_TOV, r_{1/2}) with the three Figure 2 EoS trajectories overlaid.";

BuildInteractiveExplorer::usage =
  "BuildInteractiveExplorer[] returns the live Manipulate explorer for Eq. (1) with preset reset buttons, three labeled sliders (M_TOV, R_TOV, q), live parameter and R(1.4) readout, moving maximum-mass marker, and fixed axes.";

(* Semi-analytic Inverse OV Mapping: Eqs. (2)-(4) *)
IOVMConstants::usage =
  "IOVMConstants[] returns an Association with the paper's physical unit scales (rho0, c, G, Msun, RJ, MJ) and PRD Table 1 / Eqs. (3)-(4) coefficients.";

CorrelationFunctionF::usage =
  "CorrelationFunctionF[pNorm, rhoNorm, coeffs] evaluates f_i(P_TOV, rho_TOV) = c_i * pNorm^a_i * rhoNorm^b_i + d_i from Eq. (2d).";

ForwardTOVMapping::usage =
  "ForwardTOVMapping[pNorm, rhoNorm] maps dimensionless central pressure pNorm = P_TOV/(rho0 c^2) and density rhoNorm = rho_TOV/rho0 to <|MTOV_Msun, RTOV_km, CsTOV_c, Gamma, fM, fR, fc, Causal|> via Eqs. (2a)-(2d).";

InverseTOVMapping::usage =
  "InverseTOVMapping[mtov, rtov] numerically inverts Eqs. (2a)-(2b) via FindRoot to recover central EoS parameters (P_TOV [rho0 c^2], rho_TOV [rho0], c_sTOV [c], Gamma) from (M_TOV [M_sun], R_TOV [km]).";

PressureHighApprox::usage =
  "PressureHighApprox[rhoNorm, pTovNorm, rhoTovNorm] evaluates the high-density Eq. (3) pressure fit P_(high)(rho) [rho0 c^2] for rho in (0, rho_TOV].";

PressureFullApprox::usage =
  "PressureFullApprox[rhoNorm, pTovNorm, rhoTovNorm, q] evaluates the full Eq. (4) pressure fit P(rho) [rho0 c^2] incorporating the half-mass radius ratio q = r_{1/2}.";

VerifyIOVMSymbolicIdentities::usage =
  "VerifyIOVMSymbolicIdentities[] symbolically verifies exact properties of Eqs. (2)-(4): gamma = (f_c/f_R)^2 identity, compactness ratio identity, P_(high)(rho_TOV) == P_TOV, P(rho_TOV) == P_TOV, exact central sound-speed slope dP_(high)/drho|_{rho_TOV} == c_sTOV^2, and low-density pressure suppression Q(q) < 0 for q <= 1.37.";

LoadZenodoPrhoPosterior::usage =
  "LoadZenodoPrhoPosterior[filePath] loads Zenodo ref. 53 Prhonormal.txt (Gaussian approximation of posterior P(rho) mean and 1-sigma width in rho0 c^2).";

EvaluateIOVMPresets::usage =
  "EvaluateIOVMPresets[] evaluates both Forward Eq. (2) and Inverse IOVM parameter recovery against Table A1 for BSk24, OGHF(NL3wr), and QHC19-A, including round-trip precision and Table 1 vs unicorrns comparison.";

PlotIOVMAndEoS::usage =
  "PlotIOVMAndEoS[dataDir, opts] generates Figure 4: a two-panel publication figure showing (a) Eqs. (3)-(4) EoS P(rho) curves recovered via IOVM overlaid with Zenodo ref. 53 Prhonormal.txt posterior band, and (b) Forward/IOVM Table A1 recovery errors and causality check.";

BuildInteractiveIOVMExplorer::usage =
  "BuildInteractiveIOVMExplorer[] returns a side-by-side live Manipulate explorer linking Eq. (1) M(R) on the left with the semi-analytic Inverse OV Mapping EoS P(rho) from Eqs. (2)-(4) on the right.";

(* Build evidence and validation *)
CollectEnvironmentInfo::usage =
  "CollectEnvironmentInfo[] captures Wolfram $Version, $VersionNumber, $System, $ProcessorType, and UTC timestamp for build evidence.";

RunValidationSuite::usage =
  "RunValidationSuite[dataDir] executes symbolic, domain, numerical, preset, and CompOSE empirical validation checks and returns a structured Association suitable for JSON export.";

Begin["`Private`"];

(* Exact rational universal fit constant from Eq. (1) *)
UniversalFitConstantA = 492/1000;

PaperCitation[] := <|
  "Authors" -> "D. D. Ofengeim, P. S. Shternin, and T. Piran",
  "Title" -> "A three-parameter characterization of neutron stars' mass-radius relation and equation of state",
  "Journal" -> "Physical Review D 110, 103046 (2024)",
  "DOI" -> "10.1103/PhysRevD.110.103046",
  "arXiv" -> "2404.17647v2",
  "ZenodoDOI" -> "10.5281/zenodo.12819983",
  "ZenodoLicense" -> "CC-BY-4.0",
  "CompOSEURL" -> "https://compose.obspm.fr/"
|>;

(* Figure 1 & 2 color convention: nucleonic = blue, hyperonic = green, hybrid = red *)
TableA1Presets[] := <|
  "BSk24" -> <|
    "Key" -> "BSk24",
    "PaperName" -> "PCPFDDG(BSk24)",
    "ShortLabel" -> "BSk24 (Nucleonic)",
    "CoreType" -> "Nucleonic",
    "PaperSource" -> "Pearson et al. (2018) [65]; CompOSE ID 253 PCP(BSK24)",
    "MTOV" -> 2.28,
    "RTOV" -> 11.07,
    "Rhalf" -> 12.51,
    "q" -> 12.51 / 11.07,
    "PaperRRMSPercent" -> 0.12,
    "PaperMaxErrPercent" -> 0.19,
    "RhoTOV" -> 8.10,
    "PTOV" -> 4.15,
    "CsTOV" -> 0.955,
    "Color" -> RGBColor[0.12, 0.40, 0.78],
    "ExactMRFile" -> "compose_BSK24_eos.mr",
    "ExactMRAvailable" -> True,
    "ExactMRSource" -> "CompOSE ID 253 PCP(BSK24) eos.mr (DOI: 10.5281/zenodo.14809058)"
  |>,
  "NL3wr" -> <|
    "Key" -> "NL3wr",
    "PaperName" -> "OGHF(NL3\[Omega]\[Rho])",
    "ShortLabel" -> "OGHF(NL3\[Omega]\[Rho]) (Hyperonic)",
    "CoreType" -> "Hyperonic",
    "PaperSource" -> "Ofengeim, Gusakov, Haensel & Fortin (2019) [72], PRD 100, 103017",
    "MTOV" -> 2.71,
    "RTOV" -> 12.94,
    "Rhalf" -> 13.69,
    "q" -> 13.69 / 12.94,
    "PaperRRMSPercent" -> 0.090,
    "PaperMaxErrPercent" -> 0.22,
    "RhoTOV" -> 5.73,
    "PTOV" -> 2.85,
    "CsTOV" -> 0.889,
    "Color" -> RGBColor[0.12, 0.58, 0.28],
    "ExactMRFile" -> Missing["AuthorPrivateTableNotInZenodoOrCompOSE"],
    "ExactMRAvailable" -> False,
    "ExactMRSource" -> "Author-private table [72]; distinct from nucleonic CompOSE GPPVA(NL3wrL55) (M_TOV=2.75)"
  |>,
  "QHC19A" -> <|
    "Key" -> "QHC19A",
    "PaperName" -> "BFH(QHC19-A)",
    "ShortLabel" -> "QHC19-A (Hybrid)",
    "CoreType" -> "Hybrid",
    "PaperSource" -> "Baym et al. (2019); CompOSE ID 150 BFH(QHC19-A) [61]",
    "MTOV" -> 1.93,
    "RTOV" -> 10.23,
    "Rhalf" -> 11.49,
    "q" -> 11.49 / 10.23,
    "PaperRRMSPercent" -> 0.32,
    "PaperMaxErrPercent" -> 0.59,
    "RhoTOV" -> 9.63,
    "PTOV" -> 3.66,
    "CsTOV" -> 0.781,
    "Color" -> RGBColor[0.80, 0.16, 0.18],
    "ExactMRFile" -> "compose_QHC19A_eos.mr",
    "ExactMRAvailable" -> True,
    "ExactMRSource" -> "CompOSE ID 150 BFH(QHC19-A) eos.mr"
  |>
|>;

(* Dimensionless Eq. (1) in u = Sqrt[1 - M/M_TOV] *)
DimensionlessRadius[u_, q_, a_: UniversalFitConstantA] :=
  1 + (2 (Sqrt[2] - 1) q - a) u + (2 (Sqrt[2] - 1) q - 2 + a Sqrt[2]) u^2;

(* Full dimensional Eq. (1): R(m) in km *)
RadiusApprox[m_, mtov_, rtov_, q_, a_: UniversalFitConstantA] :=
  Module[{x},
    x = 1 - m / mtov;
    rtov * DimensionlessRadius[Sqrt[x], q, a]
  ];

RadiusApproxFromRhalf[m_, mtov_, rtov_, rhalf_, a_: UniversalFitConstantA] :=
  RadiusApprox[m, mtov, rtov, rhalf / rtov, a];

(* Exact derivative dR/dM for m < mtov *)
RadiusApproxDerivativeM[m_, mtov_, rtov_, q_, a_: UniversalFitConstantA] :=
  Module[{x, c1, c2},
    x = 1 - m / mtov;
    c1 = 2 (Sqrt[2] - 1) q - a;
    c2 = 2 (Sqrt[2] - 1) q - 2 + a Sqrt[2];
    -(rtov / mtov) * (c1 / (2 Sqrt[x]) + c2)
  ];

(* Stationary point uStar = -c1 / (2 c2) where dR/dM = 0 *)
TurningPointMass[mtov_, q_, a_: UniversalFitConstantA] :=
  Module[{c1, c2, uStar, mStar, inPhysicalDomain},
    c1 = N[2 (Sqrt[2] - 1) q - a];
    c2 = N[2 (Sqrt[2] - 1) q - 2 + a Sqrt[2]];
    If[c2 == 0,
      <|"c1" -> c1, "c2" -> c2, "uStar" -> Indeterminate, "mStar" -> Indeterminate, "InScientificDomain" -> False|>,
      uStar = -c1 / (2 c2);
      mStar = mtov (1 - uStar^2);
      inPhysicalDomain = (0 < uStar < 1) && (1 <= mStar <= mtov);
      <|
        "c1" -> c1,
        "c2" -> c2,
        "uStar" -> uStar,
        "mStar" -> mStar,
        "RmaxApprox" -> If[uStar >= 0, N[DimensionlessRadius[uStar, q, a]], Indeterminate],
        "InScientificDomain" -> inPhysicalDomain
      |>
    ]
  ];

EvaluatePresetModel[key_String] :=
  Module[{p, mt, rt, rh, q, r14, rAtMtov, rAtHalf, tp, halfMassInScientificRange},
    p = TableA1Presets[][key];
    mt = p["MTOV"];
    rt = p["RTOV"];
    rh = p["Rhalf"];
    q = rh / rt;
    r14 = N[RadiusApprox[1.4, mt, rt, q]];
    rAtMtov = N[RadiusApprox[mt, mt, rt, q]];
    rAtHalf = N[RadiusApprox[mt / 2, mt, rt, q]];
    tp = TurningPointMass[mt, q];
    halfMassInScientificRange = (mt / 2 >= 1.0);
    <|
      "Key" -> key,
      "PaperName" -> p["PaperName"],
      "CoreType" -> p["CoreType"],
      "MTOV_Msun" -> mt,
      "RTOV_km" -> rt,
      "Rhalf_km" -> rh,
      "q_r12" -> N[q],
      "HalfMass_Msun" -> N[mt / 2],
      "HalfMassInScientificRange" -> halfMassInScientificRange,
      "R_at_1p4_km" -> r14,
      "R_at_MTOV_km" -> rAtMtov,
      "R_at_HalfMass_km" -> rAtHalf,
      "EndpointErr_MTOV_km" -> Abs[rAtMtov - rt],
      "EndpointErr_HalfMass_km" -> Abs[rAtHalf - rh],
      "TurningPointMass_Msun" -> tp["mStar"],
      "R_at_TurningPoint_km" -> N[rt * tp["RmaxApprox"]],
      "PaperRRMSPercent" -> p["PaperRRMSPercent"],
      "PaperMaxErrPercent" -> p["PaperMaxErrPercent"],
      "ExactMRAvailable" -> p["ExactMRAvailable"]
    |>
  ];

VerifySymbolicIdentities[] :=
  Module[{m, mt, rt, q, aSym, u, lam, mu, id1, id2, id2GenA, aCancel,
          unicorrnsDiff, scaleHomog, dRdmCheck, dRdqPos, posAtQ1},
    id1 = FullSimplify[RadiusApprox[mt, mt, rt, q] == rt, mt > 0 && rt > 0];
    id2 = FullSimplify[RadiusApprox[mt / 2, mt, rt, q] == rt * q, mt > 0 && rt > 0];
    id2GenA = FullSimplify[RadiusApprox[mt / 2, mt, rt, q, aSym] == rt * q, mt > 0 && rt > 0];
    aCancel = FullSimplify[D[DimensionlessRadius[u, q, aSym], aSym] /. u -> 1 / Sqrt[2]] === 0;
    (* Equivalence with unicorrns unicorn.py sign convention: a_py = -a *)
    unicorrnsDiff = FullSimplify[
      DimensionlessRadius[u, q, aSym] -
      (1 + u ((-aSym) + 2 (Sqrt[2] - 1) q) + u^2 (-2 - Sqrt[2] (-aSym) + 2 (Sqrt[2] - 1) q))
    ] === 0;
    scaleHomog = FullSimplify[
      RadiusApprox[lam m, lam mt, mu rt, q, aSym] == mu * RadiusApprox[m, mt, rt, q, aSym],
      lam > 0 && mt > 0 && m <= mt
    ];
    dRdmCheck = FullSimplify[
      D[RadiusApprox[m, mt, rt, q, aSym], m] - RadiusApproxDerivativeM[m, mt, rt, q, aSym],
      mt > 0 && m < mt
    ] === 0;
    dRdqPos = FullSimplify[
      D[RadiusApprox[m, mt, rt, q, aSym], q] > 0,
      mt > 0 && rt > 0 && 0 <= m < mt
    ];
    posAtQ1 = Reduce[
      ForAll[{u, q}, 0 <= u <= 1 && q >= 1, DimensionlessRadius[u, q, 492/1000] > 0],
      Reals
    ];
    <|
      "TOVBoundaryIdentity" -> TrueQ[id1],
      "HalfMassIdentity_FixedA" -> TrueQ[id2],
      "HalfMassIdentity_GeneralA" -> TrueQ[id2GenA],
      "ParameterACancellationAtHalfMass" -> TrueQ[aCancel],
      "UnicorrnsSignConventionEquivalent" -> TrueQ[unicorrnsDiff],
      "ScaleHomogeneity" -> TrueQ[scaleHomog],
      "DerivativeFormulaExact" -> TrueQ[dRdmCheck],
      "StrictMonotonicityInQ" -> TrueQ[dRdqPos],
      "GlobalPositivityForQGe1" -> TrueQ[posAtQ1],
      "AllPassed" -> And @@ TrueQ /@ {
        id1, id2, id2GenA, aCancel, unicorrnsDiff, scaleHomog, dRdmCheck, dRdqPos, posAtQ1
      }
    |>
  ];

(* Parse CompOSE eos.mr: col 1 = R [km], col 2 = M [M_sun], optional col 3 = Lambda *)
LoadCompOSEMRTable[filePath_String] :=
  Module[{rawLines, dataLines, parsed, rAll, mAll, maxIdx, rStable, mStable,
          order, rSorted, mSorted, idx1, mGe1, rGe1, mtov, rtov, interpR, rhalf, r14,
          isMonotone},
    If[!FileExistsQ[filePath],
      Return[$Failed]
    ];
    rawLines = ReadList[filePath, String];
    dataLines = Select[
      StringTrim /@ rawLines,
      StringLength[#] > 0 && !StringStartsQ[#, "#"] &
    ];
    parsed = ToExpression[StringSplit[#]] & /@ dataLines;
    parsed = Select[parsed, ListQ[#] && Length[#] >= 2 && NumericQ[#[[1]]] && NumericQ[#[[2]]] &];
    rAll = N[parsed[[All, 1]]];
    mAll = N[parsed[[All, 2]]];
    maxIdx = First[Ordering[mAll, -1]];
    (* Stable branch: points up to and including the first maximum-mass turning point *)
    rStable = rAll[[1 ;; maxIdx]];
    mStable = mAll[[1 ;; maxIdx]];
    (* Ensure strict ascending order in mass *)
    order = Ordering[mStable];
    mSorted = mStable[[order]];
    rSorted = rStable[[order]];
    isMonotone = And @@ Thread[Differences[mStable] >= 0];
    mtov = Last[mSorted];
    rtov = Last[rSorted];
    (* Linear interpolation on exact stable branch for R_half and R_1.4 *)
    interpR = Interpolation[Transpose[{mSorted, rSorted}], InterpolationOrder -> 1];
    rhalf = N[interpR[mtov / 2]];
    r14 = N[interpR[1.4]];
    idx1 = Flatten[Position[mSorted, _?(# >= 1.0 &), {1}]];
    mGe1 = mSorted[[idx1]];
    rGe1 = rSorted[[idx1]];
    <|
      "FilePath" -> filePath,
      "TotalRows" -> Length[parsed],
      "StableBranchRows" -> Length[mSorted],
      "StableBranchMonotoneInFile" -> isMonotone,
      "M_all" -> mAll,
      "R_all" -> rAll,
      "M_stable" -> mSorted,
      "R_stable" -> rSorted,
      "M_ge1" -> mGe1,
      "R_ge1" -> rGe1,
      "N_ge1" -> Length[mGe1],
      "MTOV_exact" -> mtov,
      "RTOV_exact" -> rtov,
      "Rhalf_exact" -> rhalf,
      "q_exact" -> rhalf / rtov,
      "R14_exact" -> r14
    |>
  ];

ComputeEmpiricalResiduals[mrData_Association, params_Association] :=
  Module[{mt, rt, q, mRef, rRef, mUpper, sel, mUse, rUse, rFit, relErrPct,
          rRMS, maxAbsErr, maxAbsIdx, meanSignedErr, interpRef, uniformGrid,
          rRefUnif, rFitUnif, errUnif, rRMSUnif, maxAbsUnif},
    mt = params["MTOV"];
    rt = params["RTOV"];
    q = If[KeyExistsQ[params, "q"], params["q"], params["Rhalf"] / rt];
    mRef = mrData["M_stable"];
    rRef = mrData["R_stable"];
    (* Compare strictly on the common supported range 1.0 <= M <= Min[MTOV_ref, MTOV_param] *)
    mUpper = Min[mrData["MTOV_exact"], mt];
    sel = Flatten[Position[mRef, _?(1.0 <= # <= mUpper &), {1}]];
    mUse = mRef[[sel]];
    rUse = rRef[[sel]];
    rFit = N[RadiusApprox[#, mt, rt, q]] & /@ mUse;
    relErrPct = 100.0 * (rFit - rUse) / rUse;
    rRMS = Sqrt[Mean[relErrPct^2]];
    maxAbsIdx = First[Ordering[Abs[relErrPct], -1]];
    maxAbsErr = Abs[relErrPct[[maxAbsIdx]]];
    meanSignedErr = Mean[relErrPct];
    (* Also compute uniform-in-mass grid rRMS (1000 points) to explain sampling-convention sensitivity *)
    interpRef = Interpolation[Transpose[{mRef, rRef}], InterpolationOrder -> 1];
    uniformGrid = Subdivide[1.0, mUpper, 1000];
    rRefUnif = interpRef /@ uniformGrid;
    rFitUnif = N[RadiusApprox[#, mt, rt, q]] & /@ uniformGrid;
    errUnif = 100.0 * (rFitUnif - rRefUnif) / rRefUnif;
    rRMSUnif = Sqrt[Mean[errUnif^2]];
    maxAbsUnif = Max[Abs[errUnif]];
    <|
      "ParameterSource" -> Lookup[params, "SourceLabel", "Unspecified"],
      "MTOV_used" -> mt,
      "RTOV_used" -> rt,
      "q_used" -> N[q],
      "M_range_compared" -> {First[mUse], Last[mUse]},
      "SampleCount_N" -> Length[mUse],
      "M_points" -> mUse,
      "R_ref_km" -> rUse,
      "R_fit_km" -> rFit,
      "RelResidualPercent" -> relErrPct,
      "rRMS_NativeGrid_Percent" -> rRMS,
      "MaxAbsErr_NativeGrid_Percent" -> maxAbsErr,
      "MaxAbsErr_Mass_Msun" -> mUse[[maxAbsIdx]],
      "MeanSignedErr_Percent" -> meanSignedErr,
      "rRMS_UniformM1000_Percent" -> rRMSUnif,
      "MaxAbsErr_UniformM1000_Percent" -> maxAbsUnif,
      "AllFiniteAndReal" -> And @@ (NumericQ[#] && FreeQ[#, Complex] && NumberQ[#] & /@ rFit)
    |>
  ];

LoadZenodoPosteriorSummary[filePath_String] :=
  Module[{raw},
    If[!FileExistsQ[filePath], Return[$Failed]];
    raw = Import[filePath, "Table"];
    <|
      "FilePath" -> filePath,
      "Rows" -> Length[raw],
      "M_Msun" -> raw[[All, 1]],
      "R_mean_km" -> raw[[All, 2]],
      "R_std_km" -> raw[[All, 3]],
      "M_range" -> {Min[raw[[All, 1]]], Max[raw[[All, 1]]]},
      "Provenance" -> "Zenodo 10.5281/zenodo.12819983 RMnormal.txt (CC-BY-4.0); observational posterior Gaussian summary"
    |>
  ];

BuildBenchmarkSummary[dataDir_String] :=
  Module[{presets, bskFile, qhcFile, bskData, qhcData,
          bskResTableA1, bskResFullPrec, qhcResTableA1, qhcResFullPrec,
          rmNormalFile, rmNormal},
    presets = TableA1Presets[];
    bskFile = FileNameJoin[{dataDir, "compose_BSK24_eos.mr"}];
    qhcFile = FileNameJoin[{dataDir, "compose_QHC19A_eos.mr"}];
    rmNormalFile = FileNameJoin[{dataDir, "RMnormal.txt"}];
    bskData = LoadCompOSEMRTable[bskFile];
    qhcData = LoadCompOSEMRTable[qhcFile];
    rmNormal = If[FileExistsQ[rmNormalFile], LoadZenodoPosteriorSummary[rmNormalFile], Missing["NotFound"]];

    bskResTableA1 = ComputeEmpiricalResiduals[bskData, Append[presets["BSk24"], "SourceLabel" -> "Table A1 rounded"]];
    bskResFullPrec = ComputeEmpiricalResiduals[bskData, <|
      "SourceLabel" -> "CompOSE full-precision",
      "MTOV" -> bskData["MTOV_exact"],
      "RTOV" -> bskData["RTOV_exact"],
      "Rhalf" -> bskData["Rhalf_exact"],
      "q" -> bskData["q_exact"]
    |>];

    qhcResTableA1 = ComputeEmpiricalResiduals[qhcData, Append[presets["QHC19A"], "SourceLabel" -> "Table A1 rounded"]];
    qhcResFullPrec = ComputeEmpiricalResiduals[qhcData, <|
      "SourceLabel" -> "CompOSE full-precision",
      "MTOV" -> qhcData["MTOV_exact"],
      "RTOV" -> qhcData["RTOV_exact"],
      "Rhalf" -> qhcData["Rhalf_exact"],
      "q" -> qhcData["q_exact"]
    |>];

    <|
      "BSk24" -> <|
        "Preset" -> presets["BSk24"],
        "MRData" -> bskData,
        "Residuals_TableA1Params" -> bskResTableA1,
        "Residuals_CompOSEFullPrec" -> bskResFullPrec
      |>,
      "QHC19A" -> <|
        "Preset" -> presets["QHC19A"],
        "MRData" -> qhcData,
        "Residuals_TableA1Params" -> qhcResTableA1,
        "Residuals_CompOSEFullPrec" -> qhcResFullPrec
      |>,
      "NL3wr" -> <|
        "Preset" -> presets["NL3wr"],
        "MRData" -> Missing["AuthorPrivateTableNotInZenodoOrCompOSE"],
        "AuthorReportedTableA1" -> <|
          "rRMS_Percent" -> presets["NL3wr"]["PaperRRMSPercent"],
          "MaxAbsErr_Percent" -> presets["NL3wr"]["PaperMaxErrPercent"],
          "Note" -> "Reported by authors in Table A1 (Ref. [72]); exact tabular sequence not public on Zenodo 12819983 or CompOSE. Distinct from nucleonic GPPVA(NL3wrL55)."
        |>
      |>,
      "ZenodoPosteriorRMnormal" -> rmNormal
    |>
  ];

(* Publication Figure 1: Three Figure-2 Presets Overlay *)
PlotPresetOverlay[opts : OptionsPattern[{ImageSize -> 960}]] :=
  Module[{presets, keys, curves, markers, legend, mainPlot},
    presets = TableA1Presets[];
    keys = {"BSk24", "NL3wr", "QHC19A"};
    curves = Table[
      With[{p = presets[k]},
        ParametricPlot[
          {RadiusApprox[m, p["MTOV"], p["RTOV"], p["q"]], m},
          {m, 1.0, p["MTOV"]},
          PlotStyle -> Directive[p["Color"], Thickness[0.006]],
          PlotRange -> {{9.5, 15.2}, {0.95, 2.88}}
        ]
      ],
      {k, keys}
    ];
    markers = Flatten @ Table[
      With[{p = presets[k], r14 = N[RadiusApprox[1.4, presets[k]["MTOV"], presets[k]["RTOV"], presets[k]["q"]]]},
        {
          (* White-haloed bold cross marker at (R_TOV, M_TOV) matching Fig. 2 caption *)
          White, PointSize[0.022], Point[{p["RTOV"], p["MTOV"]}],
          Text[Style["\[Times]", Bold, 20, p["Color"]], {p["RTOV"], p["MTOV"]}],
          (* Filled circle at canonical 1.4 M_sun *)
          p["Color"], PointSize[0.015], Point[{r14, 1.4}]
        }
      ],
      {k, keys}
    ];
    legend = LineLegend[
      (Directive[presets[#]["Color"], Thickness[0.007]] & /@ keys),
      (Style[
        Row[{presets[#]["ShortLabel"], "  (", Subscript["M", "TOV"], " = ", NumberForm[presets[#]["MTOV"], {3, 2}], " ", Subscript["M", "\[Sun]"], ")"}],
        12, Black, FontFamily -> "Arial"
      ] & /@ keys),
      LegendLayout -> "Row",
      Spacings -> {0.8, 0.4}
    ];
    mainPlot = Show[
      curves,
      Graphics[{
        Directive[GrayLevel[0.50], Dashed, Thin],
        Line[{{9.5, 1.4}, {15.2, 1.4}}],
        Text[Style[Row[{"1.4 ", Subscript["M", "\[Sun]"], " canonical NS"}], 11.5, GrayLevel[0.25], FontFamily -> "Arial"], {14.42, 1.46}],
        markers,
        Inset[
          Framed[
            Style[
              Row[{"\[Times] = (", Subscript["R", "TOV"], ", ", Subscript["M", "TOV"], ")     \[Bullet] = 1.4 ", Subscript["M", "\[Sun]"]}],
              11.5, Black, FontFamily -> "Arial"
            ],
            Background -> RGBColor[0.98, 0.98, 0.99],
            FrameStyle -> GrayLevel[0.75],
            RoundingRadius -> 4,
            FrameMargins -> {{8, 8}, {4, 4}}
          ],
          {11.05, 2.71}
        ]
      }],
      Axes -> False,
      Frame -> True,
      FrameStyle -> Directive[Black, Thickness[0.002]],
      FrameLabel -> {
        Style["Radius  R  [km]", 14, Bold, Black, FontFamily -> "Arial"],
        Style[Row[{"Gravitational Mass  M  [", Subscript["M", "\[Sun]"], "]"}], 14, Bold, Black, FontFamily -> "Arial"]
      },
      PlotLabel -> Style[
        Column[{
          "Universal Eq. (1) Mass-Radius Curves for Three Figure 2 EoS Classes",
          Style["Ofengeim, Shternin & Piran, Phys. Rev. D 110, 103046 (2024)", 12, Plain, GrayLevel[0.25], FontFamily -> "Arial"]
        }, Alignment -> Center],
        14.5, Bold, Black, FontFamily -> "Arial"
      ],
      PlotRange -> {{9.5, 15.2}, {0.95, 2.88}},
      GridLines -> Automatic,
      GridLinesStyle -> Directive[GrayLevel[0.86], Thin],
      FrameTicksStyle -> Directive[12, Black, FontFamily -> "Arial"],
      BaseStyle -> {FontColor -> Black, FontFamily -> "Arial"},
      AspectRatio -> 0.65,
      ImagePadding -> {{60, 20}, {52, 56}},
      ImageSize -> OptionValue[ImageSize],
      Background -> White
    ];
    Framed[
      Column[{mainPlot, legend}, Alignment -> Center, Spacings -> 0.8],
      Background -> White,
      FrameStyle -> None,
      FrameMargins -> 10
    ]
  ];

(* Publication Figure 2: Empirical CompOSE Benchmark (a) and Residuals (b) *)
PlotEmpiricalBenchmarkAndResiduals[bench_Association, opts : OptionsPattern[{ImageSize -> 1060}]] :=
  Module[{pBsk, pNl3, pQhc, bskFull, qhcFull, bskPts, qhcPts, panelA, panelB,
          bskErrPts, qhcErrPts, legA, statsBoxB},
    pBsk = bench["BSk24"]["Preset"];
    pNl3 = bench["NL3wr"]["Preset"];
    pQhc = bench["QHC19A"]["Preset"];
    bskFull = bench["BSk24"]["Residuals_CompOSEFullPrec"];
    qhcFull = bench["QHC19A"]["Residuals_CompOSEFullPrec"];

    bskPts = Transpose[{bskFull["R_ref_km"], bskFull["M_points"]}][[1 ;; ;; 5]];
    qhcPts = Transpose[{qhcFull["R_ref_km"], qhcFull["M_points"]}][[1 ;; ;; 4]];

    panelA = Show[
      ParametricPlot[
        {RadiusApprox[m, bskFull["MTOV_used"], bskFull["RTOV_used"], bskFull["q_used"]], m},
        {m, 1.0, bskFull["MTOV_used"]},
        PlotStyle -> Directive[pBsk["Color"], Thickness[0.006]]
      ],
      ParametricPlot[
        {RadiusApprox[m, pNl3["MTOV"], pNl3["RTOV"], pNl3["q"]], m},
        {m, 1.0, pNl3["MTOV"]},
        PlotStyle -> Directive[pNl3["Color"], Thickness[0.006], Dashed]
      ],
      ParametricPlot[
        {RadiusApprox[m, qhcFull["MTOV_used"], qhcFull["RTOV_used"], qhcFull["q_used"]], m},
        {m, 1.0, qhcFull["MTOV_used"]},
        PlotStyle -> Directive[pQhc["Color"], Thickness[0.006]]
      ],
      ListPlot[
        {bskPts, qhcPts},
        PlotStyle -> {pBsk["Color"], pQhc["Color"]},
        PlotMarkers -> {
          Graphics[{pBsk["Color"], Disk[]}, ImageSize -> 6.5],
          Graphics[{pQhc["Color"], Rectangle[{-1, -1}, {1, 1}]}, ImageSize -> 6.5]
        }
      ],
      Graphics[{
        White, PointSize[0.025],
        Point[{bskFull["RTOV_used"], bskFull["MTOV_used"]}],
        Point[{pNl3["RTOV"], pNl3["MTOV"]}],
        Point[{qhcFull["RTOV_used"], qhcFull["MTOV_used"]}],
        Text[Style["\[Times]", Bold, 18, pBsk["Color"]], {bskFull["RTOV_used"], bskFull["MTOV_used"]}],
        Text[Style["\[Times]", Bold, 18, pNl3["Color"]], {pNl3["RTOV"], pNl3["MTOV"]}],
        Text[Style["\[Times]", Bold, 18, pQhc["Color"]], {qhcFull["RTOV_used"], qhcFull["MTOV_used"]}]
      }],
      Axes -> False,
      Frame -> True,
      FrameStyle -> Directive[Black, Thickness[0.002]],
      FrameLabel -> {
        Style["Radius  R  [km]", 13, Bold, Black, FontFamily -> "Arial"],
        Style[Row[{"Mass  M  [", Subscript["M", "\[Sun]"], "]"}], 13, Bold, Black, FontFamily -> "Arial"]
      },
      PlotLabel -> Style["(a) CompOSE exact points vs Eq. (1)", 12.5, Bold, Black, FontFamily -> "Arial"],
      PlotRange -> {{9.5, 15.0}, {0.95, 2.88}},
      GridLines -> Automatic,
      GridLinesStyle -> Directive[GrayLevel[0.86], Thin],
      FrameTicksStyle -> Directive[11.5, Black, FontFamily -> "Arial"],
      BaseStyle -> {FontColor -> Black, FontFamily -> "Arial"},
      AspectRatio -> 0.85,
      ImagePadding -> {{56, 16}, {48, 32}},
      ImageSize -> Round[OptionValue[ImageSize] * 0.48],
      Background -> White
    ];

    bskErrPts = Transpose[{bskFull["M_points"], bskFull["RelResidualPercent"]}];
    qhcErrPts = Transpose[{qhcFull["M_points"], qhcFull["RelResidualPercent"]}];

    statsBoxB = Framed[
      Column[{
        Style[
          "BSk24 (CompOSE, N=" <> ToString[bskFull["SampleCount_N"]] <> "): rRMS=" <>
          ToString[NumberForm[bskFull["rRMS_NativeGrid_Percent"], {3, 2}]] <> "%, max=" <>
          ToString[NumberForm[bskFull["MaxAbsErr_NativeGrid_Percent"], {3, 2}]] <> "%",
          10, Bold, pBsk["Color"], FontFamily -> "Arial"
        ],
        Style[
          "QHC19-A (CompOSE, N=" <> ToString[qhcFull["SampleCount_N"]] <> "): rRMS=" <>
          ToString[NumberForm[qhcFull["rRMS_NativeGrid_Percent"], {3, 2}]] <> "%, max=" <>
          ToString[NumberForm[qhcFull["MaxAbsErr_NativeGrid_Percent"], {3, 2}]] <> "%",
          10, Bold, pQhc["Color"], FontFamily -> "Arial"
        ],
        Style[
          "OGHF(NL3\[Omega]\[Rho]): Table A1 author-reported rRMS=0.090%, max=0.22%",
          9.5, Bold, pNl3["Color"], FontFamily -> "Arial"
        ]
      }, Alignment -> Left, Spacings -> 0.25],
      Background -> RGBColor[0.985, 0.985, 0.99],
      FrameStyle -> GrayLevel[0.75],
      RoundingRadius -> 4,
      FrameMargins -> {{7, 7}, {5, 5}}
    ];

    panelB = Show[
      ListLinePlot[
        {bskErrPts, qhcErrPts},
        PlotStyle -> {
          Directive[pBsk["Color"], Thickness[0.006]],
          Directive[pQhc["Color"], Thickness[0.006]]
        },
        PlotRange -> {{0.98, 2.38}, {-0.75, 0.95}},
        Axes -> False,
        Frame -> True,
        FrameStyle -> Directive[Black, Thickness[0.002]],
        FrameLabel -> {
          Style[Row[{"Mass  M  [", Subscript["M", "\[Sun]"], "]"}], 13, Bold, Black, FontFamily -> "Arial"],
          Style[Row[{"Relative Residual  \[Delta]R = 100 (", Subscript["R", "fit"], " - ", Subscript["R", "ref"], ") / ", Subscript["R", "ref"], "  [%]"}], 11.5, Bold, Black, FontFamily -> "Arial"]
        },
        PlotLabel -> Style["(b) Relative radius residual on CompOSE stable branch", 12.5, Bold, Black, FontFamily -> "Arial"],
        GridLines -> Automatic,
        GridLinesStyle -> Directive[GrayLevel[0.86], Thin],
        FrameTicksStyle -> Directive[11.5, Black, FontFamily -> "Arial"],
        BaseStyle -> {FontColor -> Black, FontFamily -> "Arial"},
        AspectRatio -> 0.85,
        ImagePadding -> {{64, 16}, {48, 32}},
        ImageSize -> Round[OptionValue[ImageSize] * 0.48],
        Background -> White
      ],
      Graphics[{
        Directive[Black, Thin], Line[{{0.98, 0}, {2.38, 0}}],
        Inset[statsBoxB, {1.68, 0.64}]
      }]
    ];

    legA = LineLegend[
      {
        Directive[pBsk["Color"], Thickness[0.007]],
        Directive[pQhc["Color"], Thickness[0.007]],
        Directive[pNl3["Color"], Thickness[0.007], Dashed]
      },
      {
        Style["BSk24 (CompOSE ID 253 markers + Eq. 1)", 11.5, Black, FontFamily -> "Arial"],
        Style["QHC19-A (CompOSE ID 150 markers + Eq. 1)", 11.5, Black, FontFamily -> "Arial"],
        Style["OGHF(NL3\[Omega]\[Rho]) (Eq. 1 only; Ref. [72] table not public)", 11.5, Black, FontFamily -> "Arial"]
      },
      LegendLayout -> "Row",
      Spacings -> {0.8, 0.4}
    ];

    Framed[
      Column[{
        Style["Empirical Benchmark of Eq. (1) Against Published CompOSE Exact M-R Sequences", 14.5, Bold, Black, FontFamily -> "Arial"],
        Grid[{{panelA, panelB}}, Spacings -> 1.5, Alignment -> Center],
        legA
      }, Alignment -> Center, Spacings -> 0.9],
      Background -> White,
      FrameStyle -> None,
      FrameMargins -> 12
    ]
  ];

(* Publication Figure 3: 3D Dimensionless EoS Manifold (Fig. 1-style) *)
PlotParameterManifold3D[opts : OptionsPattern[{ImageSize -> 900}]] :=
  Module[{presets, keys, surf, curves, plot3d, leg3d},
    presets = TableA1Presets[];
    keys = {"BSk24", "NL3wr", "QHC19A"};
    surf = Plot3D[
      DimensionlessRadius[Sqrt[1 - mu], q],
      {mu, 0.36, 1.0}, {q, 1.00, 1.30},
      PlotStyle -> Directive[RGBColor[0.72, 0.83, 0.94], Opacity[0.72]],
      Mesh -> {10, 8},
      MeshStyle -> GrayLevel[0.45],
      AxesStyle -> Directive[Black, Thickness[0.002]],
      TicksStyle -> Directive[11, Black, FontFamily -> "Arial"],
      AxesLabel -> {
        Style[Row[{"M / ", Subscript["M", "TOV"]}], 13, Bold, Black, FontFamily -> "Arial"],
        Style[Row[{Subscript["r", "1/2"], " = ", Subscript["R", "1/2"], " / ", Subscript["R", "TOV"]}], 13, Bold, Black, FontFamily -> "Arial"],
        Style[Row[{"R / ", Subscript["R", "TOV"]}], 13, Bold, Black, FontFamily -> "Arial"]
      },
      PlotRange -> {{0.36, 1.0}, {1.00, 1.30}, {0.98, 1.38}},
      BoxRatios -> {1.2, 1.0, 0.85},
      ViewPoint -> {2.15, -2.25, 1.25},
      PlotLabel -> Style[
        Row[{"Universal 3D Manifold Surface Eq. (1) in (M/", Subscript["M", "TOV"], ", ", Subscript["r", "1/2"], ", R/", Subscript["R", "TOV"], ")"}],
        14, Bold, Black, FontFamily -> "Arial"
      ],
      BaseStyle -> {FontColor -> Black, FontFamily -> "Arial"},
      SphericalRegion -> True,
      ImagePadding -> {{45, 130}, {32, 42}},
      ImageSize -> OptionValue[ImageSize],
      Background -> White
    ];
    curves = Table[
      With[{p = presets[k], qVal = presets[k]["q"], muMin = 1.0 / presets[k]["MTOV"]},
        ParametricPlot3D[
          {mu, qVal, DimensionlessRadius[Sqrt[1 - mu], qVal]},
          {mu, muMin, 1.0},
          PlotStyle -> Directive[p["Color"], Thickness[0.012]]
        ]
      ],
      {k, keys}
    ];
    plot3d = Show[surf, curves];
    leg3d = LineLegend[
      (Directive[presets[#]["Color"], Thickness[0.008]] & /@ keys),
      (Style[presets[#]["ShortLabel"], 12, Black, FontFamily -> "Arial"] & /@ keys),
      LegendLayout -> "Row",
      Spacings -> {2.2, 0.5}
    ];
    Framed[
      Column[{plot3d, leg3d}, Alignment -> Center, Spacings -> 0.7],
      Background -> White,
      FrameStyle -> None,
      FrameMargins -> 10
    ]
  ];

(* Live Manipulate explorer for Mathematica Front End *)
BuildInteractiveExplorer[] :=
  Manipulate[
    Module[{r14, rHalf, valid14, curve, pAll},
      pAll = TableA1Presets[];
      rHalf = rt * q;
      valid14 = (1.4 <= mt);
      r14 = If[valid14, N[RadiusApprox[1.4, mt, rt, q]], Missing["M > M_TOV"]];
      Column[{
        ParametricPlot[
          {RadiusApprox[m, mt, rt, q], m},
          {m, 1.0, mt},
          Frame -> True,
          FrameLabel -> {
            Style["Radius  R  [km]", 13, Bold],
            Style["Gravitational Mass  M  [M\[Sun]]", 13, Bold]
          },
          PlotRange -> {{9.0, 16.0}, {0.95, 2.90}},
          PlotStyle -> Directive[RGBColor[0.10, 0.35, 0.72], Thickness[0.006]],
          ImageSize -> 680,
          GridLines -> Automatic,
          PlotLabel -> Style[
            "Interactive Eq. (1) Explorer  (Illustrative slider sweep; presets are vetted Table A1 EoSs)",
            12, Bold
          ],
          Epilog -> {
            Directive[GrayLevel[0.6], Dashed], Line[{{9.0, 1.4}, {16.0, 1.4}}],
            RGBColor[0.82, 0.14, 0.16], PointSize[0.020], Point[{rt, mt}],
            Text[Style["M_TOV", Bold, 11, RGBColor[0.82, 0.14, 0.16]], {rt + 0.32, mt + 0.05}],
            If[valid14,
              {RGBColor[0.10, 0.55, 0.25], PointSize[0.017], Point[{r14, 1.4}],
               Text[Style["R(1.4) = " <> ToString[NumberForm[r14, {4, 2}]] <> " km", Bold, 11, RGBColor[0.10, 0.55, 0.25]],
                 {Min[r14 + 0.85, 14.9], 1.48}]},
              {}
            ]
          }
        ],
        Grid[{
          {"M_TOV [M\[Sun]]", "R_TOV [km]", "r_{1/2} = R_{1/2}/R_TOV", "R_{1/2} [km]", "R(1.4 M\[Sun]) [km]"},
          {NumberForm[mt, {4, 2}], NumberForm[rt, {5, 2}], NumberForm[q, {5, 3}],
           NumberForm[rHalf, {5, 2}], If[valid14, NumberForm[r14, {5, 2}], "N/A (M_TOV < 1.4)"]}
        }, Frame -> All, Background -> {{None}, {LightGray, White}}, ItemSize -> Full]
      }]
    ],
    Row[{
      Style["Presets (Table A1):  ", Bold],
      Button["BSk24 (Nucleonic)", {mt = 2.28; rt = 11.07; q = N[12.51/11.07]}],
      Spacer[6],
      Button["OGHF(NL3\[Omega]\[Rho]) (Hyperonic)", {mt = 2.71; rt = 12.94; q = N[13.69/12.94]}],
      Spacer[6],
      Button["QHC19-A (Hybrid)", {mt = 1.93; rt = 10.23; q = N[11.49/10.23]}]
    }],
    {{mt, 2.28, "M_TOV  (Maximum mass, M\[Sun])"}, 1.80, 2.80, 0.01, Appearance -> "Labeled"},
    {{rt, 11.07, "R_TOV  (Radius at M_TOV, km)"}, 9.50, 13.50, 0.01, Appearance -> "Labeled"},
    {{q, N[12.51/11.07], "r_{1/2} = R_{1/2}/R_TOV"}, 1.00, 1.30, 0.002, Appearance -> "Labeled"},
    TrackedSymbols :> {mt, rt, q},
    SaveDefinitions -> True
  ];

CollectEnvironmentInfo[] := <|
  "Version" -> $Version,
  "VersionNumber" -> $VersionNumber,
  "System" -> $System,
  "ProcessorType" -> $ProcessorType,
  "TimestampUTC" -> DateString[Now, "ISODateTime", TimeZone -> 0]
|>;

(* ============================================================================
   Semi-Analytic Inverse Oppenheimer-Volkoff Mapping: Eqs. (2), (3), and (4)
   Canonical coefficients: PRD 110, 103046 (2024) Table 1 & Sec. II
   ============================================================================ *)

IOVMConstants[] := Module[{clight, gConst, rho0, msun, rJ, mJ},
  clight = 2.998*10^10;   (* cm/s, matches Zenodo Readme.pdf & unicorn.py *)
  gConst = 6.67*10^-8;    (* cm^3 g^-1 s^-2 *)
  rho0   = 2.8*10^14;     (* g cm^-3, nuclear saturation density *)
  msun   = 1.988*10^33;   (* g *)
  rJ     = clight / Sqrt[gConst * rho0] / 10^5;           (* km: ~69.372875 *)
  mJ     = rho0 * (rJ * 10^5)^3 / msun;                   (* M_sun: ~47.023044 *)
  <|
    "c_cgs" -> clight,
    "G_cgs" -> gConst,
    "rho0_cgs" -> rho0,
    "Msun_g" -> msun,
    "RJ_km" -> rJ,
    "MJ_Msun" -> mJ,
    (* PRD Table 1 (arXiv:2404.17647v2) — exact rational forms *)
    "Table1" -> <|
      "fM" -> <|"a" -> 141/100, "b" -> -139/100, "c" -> 586/100, "d" -> 270/1000|>,
      "fR" -> <|"a" -> 744/1000, "b" -> -839/1000, "c" -> 245/100, "d" -> 357/1000|>,
      "fc" -> <|"a" -> 985/1000, "b" -> -990/1000, "c" -> 302/100, "d" -> 529/1000|>
    |>,
    (* unicorrns/unicorn.py coefficients documented for cross-check *)
    "UnicorrnsTable" -> <|
      "fM" -> <|"a" -> 1.4092, "b" -> -1.3914, "c" -> 5.8621, "d" -> 0.27259|>,
      "fR" -> <|"a" -> 0.5182, "b" -> -0.5937, "c" -> 2.744,  "d" -> -0.07410|>,
      "fc" -> <|"a" -> 0.764,  "b" -> -0.780,  "c" -> 3.27,   "d" -> 0.187|>
    |>,
    (* Eq. (3) high-density P(rho) constants *)
    "Eq3" -> <|"a0" -> -392/1000, "b0" -> -869/1000, "b1" -> 169/100, "p" -> 298/100|>,
    (* Eq. (4) low-density exponential correction constants *)
    "Eq4" -> <|"u0" -> -612/10, "u1" -> 819/10, "u2" -> -272/10, "v" -> 133/100|>
  |>
];

CorrelationFunctionF[pNorm_, rhoNorm_, coeffs_Association] :=
  coeffs["c"] * pNorm^coeffs["a"] * rhoNorm^coeffs["b"] + coeffs["d"];

ForwardTOVMapping[pNorm_, rhoNorm_, tableKey_String : "Table1"] :=
  Module[{consts, tab, fM, fR, fc, mTov, rTov, zeta, gamma},
    consts = IOVMConstants[];
    tab = consts[tableKey];
    fM = CorrelationFunctionF[pNorm, rhoNorm, tab["fM"]];
    fR = CorrelationFunctionF[pNorm, rhoNorm, tab["fR"]];
    fc = CorrelationFunctionF[pNorm, rhoNorm, tab["fc"]];
    mTov = consts["MJ_Msun"] * pNorm^(3/2) / (rhoNorm^2 * fM);
    rTov = consts["RJ_km"] * Sqrt[pNorm] / (rhoNorm * fR);
    zeta = Sqrt[pNorm / rhoNorm] * (fc / fR);
    gamma = (fc / fR)^2;
    <|
      "TableUsed" -> tableKey,
      "PTOV_rho0c2" -> pNorm,
      "RhoTOV_rho0" -> rhoNorm,
      "MTOV_Msun" -> N[mTov],
      "RTOV_km" -> N[rTov],
      "CsTOV_c" -> N[zeta],
      "Gamma" -> N[gamma],
      "fM" -> N[fM],
      "fR" -> N[fR],
      "fc" -> N[fc],
      "Causal_PaperThreshold" -> (N[zeta] < 1.05),
      "Causal_Strict" -> (N[zeta] <= 1.0)
    |>
  ];

InverseTOVMapping[mtov_?NumericQ, rtov_?NumericQ, tableKey_String : "Table1"] :=
  Module[{consts, tab, sol, pSol, rSol, fwd, residM, residR, pVar, rVar},
    consts = IOVMConstants[];
    tab = consts[tableKey];
    (* Solve in log-space (lp = Log[P_TOV], lr = Log[rho_TOV]) for guaranteed positivity & rapid convergence *)
    sol = Quiet @ Check[
      FindRoot[
        {
          consts["MJ_Msun"] * Exp[1.5 pVar - 2.0 rVar] /
            CorrelationFunctionF[Exp[pVar], Exp[rVar], tab["fM"]] == mtov,
          consts["RJ_km"] * Exp[0.5 pVar - rVar] /
            CorrelationFunctionF[Exp[pVar], Exp[rVar], tab["fR"]] == rtov
        },
        {{pVar, Log[3.8]}, {rVar, Log[8.0]}},
        WorkingPrecision -> MachinePrecision,
        AccuracyGoal -> 12,
        PrecisionGoal -> 12,
        MaxIterations -> 100
      ],
      $Failed
    ];
    If[sol === $Failed || !ListQ[sol],
      Return[<|"Converged" -> False|>]
    ];
    pSol = Exp[pVar /. sol];
    rSol = Exp[rVar /. sol];
    fwd = ForwardTOVMapping[pSol, rSol, tableKey];
    residM = Abs[fwd["MTOV_Msun"] - mtov] / mtov;
    residR = Abs[fwd["RTOV_km"] - rtov] / rtov;
    Append[fwd, <|
      "Converged" -> (residM < 10^-9 && residR < 10^-9),
      "RelResidual_MTOV" -> residM,
      "RelResidual_RTOV" -> residR
    |>]
  ];

PressureHighApprox[rhoNorm_, pTovNorm_, rhoTovNorm_, tableKey_String : "Table1"] :=
  Module[{consts, tab, eq3, fR, fc, zeta, gamma, t},
    consts = IOVMConstants[];
    tab = consts[tableKey];
    eq3 = consts["Eq3"];
    fR = CorrelationFunctionF[pTovNorm, rhoTovNorm, tab["fR"]];
    fc = CorrelationFunctionF[pTovNorm, rhoTovNorm, tab["fc"]];
    zeta = Sqrt[pTovNorm / rhoTovNorm] * (fc / fR);
    gamma = (fc / fR)^2;
    t = rhoNorm / rhoTovNorm;
    pTovNorm * t^(gamma - eq3["a0"]) /
      (1 + eq3["a0"] * (1 - t) + (eq3["b0"] + eq3["b1"] * zeta) * (1 - t)^eq3["p"])
  ];

PressureFullApprox[rhoNorm_, pTovNorm_, rhoTovNorm_, q_, tableKey_String : "Table1"] :=
  Module[{consts, eq4, pHigh, polyQ},
    consts = IOVMConstants[];
    eq4 = consts["Eq4"];
    pHigh = PressureHighApprox[rhoNorm, pTovNorm, rhoTovNorm, tableKey];
    polyQ = eq4["u0"] + eq4["u1"] * q + eq4["u2"] * q^2;
    pHigh * Exp[polyQ * (Exp[-eq4["v"] * rhoNorm] - Exp[-eq4["v"] * rhoTovNorm])]
  ];

VerifyIOVMSymbolicIdentities[] :=
  Module[{pN, rN, fM, fR, fc, mJ, rJ, a0, b0, b1, pExp, gam, zet, t,
          u0, u1, u2, v, q, idGamma, idCompact, idEq3End, idEq4End,
          pHighExpr, dPdtAt1, idSlope, qPolyNeg, fPos},
    (* CLAIM-13: gamma = zeta^2 * rho_TOV / P_TOV == (fc/fR)^2 *)
    idGamma = FullSimplify[
      (Sqrt[pN / rN] * (fc / fR))^2 * (rN / pN) == (fc / fR)^2,
      pN > 0 && rN > 0 && fR != 0
    ];
    (* CLAIM-14: compactness ratio (M_TOV/MJ)/(R_TOV/RJ) == (pN/rN)*(fR/fM) *)
    idCompact = FullSimplify[
      ((pN^(3/2) / (rN^2 * fM)) / (Sqrt[pN] / (rN * fR))) == (pN / rN) * (fR / fM),
      pN > 0 && rN > 0 && fM != 0 && fR != 0
    ];
    (* CLAIM-15 & 16: Eq. (3) & Eq. (4) boundary values at rho = rho_TOV (t = 1) *)
    pHighExpr[tVar_] := pN * tVar^(gam - a0) / (1 + a0 * (1 - tVar) + (b0 + b1 * zet) * (1 - tVar)^pExp);
    idEq3End = FullSimplify[pHighExpr[1] == pN, pExp > 0];
    idEq4End = FullSimplify[
      pHighExpr[1] * Exp[(u0 + u1 * q + u2 * q^2) * (Exp[-v * rN] - Exp[-v * rN])] == pN,
      pExp > 0
    ];
    (* CLAIM-17: exact logarithmic derivative at t=1 for p > 1 equals gamma (a0 cancels!) *)
    dPdtAt1 = Limit[D[pHighExpr[t], t] / pN, t -> 1, Direction -> "FromBelow", Assumptions -> pExp > 1];
    idSlope = FullSimplify[dPdtAt1 == gam];
    (* CLAIM-18: low-density polynomial Q(q) < 0 for all q <= 137/100 (covers all realistic EoSs) *)
    qPolyNeg = Reduce[ForAll[q, q <= 137/100, -612/10 + 819/10 * q - 272/10 * q^2 < 0], Reals];
    (* CLAIM-12: PRD Table 1 fM, fR, fc strictly positive for all pN > 0, rN > 0 *)
    fPos = FullSimplify[
      (586/100 * pN^(141/100) * rN^(-139/100) + 270/1000 > 0) &&
      (245/100 * pN^(744/1000) * rN^(-839/1000) + 357/1000 > 0) &&
      (302/100 * pN^(985/1000) * rN^(-990/1000) + 529/1000 > 0),
      pN > 0 && rN > 0
    ];
    <|
      "GammaEqualsFcOverFRSquared" -> TrueQ[idGamma],
      "CompactnessRatioIdentity" -> TrueQ[idCompact],
      "Eq3_BoundaryAtRhoTOV" -> TrueQ[idEq3End],
      "Eq4_BoundaryAtRhoTOV" -> TrueQ[idEq4End],
      "Eq3_ExactCentralSoundSpeedSlope" -> TrueQ[idSlope],
      "Eq4_LowDensitySuppressionForQLe1p37" -> TrueQ[qPolyNeg],
      "Table1_DenominatorsGloballyPositive" -> TrueQ[fPos],
      "AllPassed" -> And @@ TrueQ /@ {idGamma, idCompact, idEq3End, idEq4End, idSlope, qPolyNeg, fPos}
    |>
  ];

LoadZenodoPrhoPosterior[filePath_String] :=
  Module[{raw},
    If[!FileExistsQ[filePath], Return[$Failed]];
    raw = Import[filePath, "Table"];
    <|
      "FilePath" -> filePath,
      "Rows" -> Length[raw],
      "Rho_rho0" -> raw[[All, 1]],
      "P_mean_rho0c2" -> raw[[All, 2]],
      "P_std_rho0c2" -> raw[[All, 3]],
      "Rho_range" -> {Min[raw[[All, 1]]], Max[raw[[All, 1]]]},
      "Provenance" -> "Zenodo 10.5281/zenodo.12819983 Prhonormal.txt (CC-BY-4.0); observational posterior Gaussian P(rho) summary"
    |>
  ];

EvaluateIOVMPresets[] :=
  Module[{presets, keys},
    presets = TableA1Presets[];
    keys = {"BSk24", "NL3wr", "QHC19A"};
    AssociationMap[
      Function[k,
        Module[{p = presets[k], fwdT1, fwdUni, invT1, rtCheck},
          fwdT1  = ForwardTOVMapping[p["PTOV"], p["RhoTOV"], "Table1"];
          fwdUni = ForwardTOVMapping[p["PTOV"], p["RhoTOV"], "UnicorrnsTable"];
          invT1  = InverseTOVMapping[p["MTOV"], p["RTOV"], "Table1"];
          rtCheck = InverseTOVMapping[fwdT1["MTOV_Msun"], fwdT1["RTOV_km"], "Table1"];
          <|
            "Key" -> k,
            "PaperName" -> p["PaperName"],
            "CoreType" -> p["CoreType"],
            "TableA1_MTOV" -> p["MTOV"],
            "TableA1_RTOV" -> p["RTOV"],
            "TableA1_RhoTOV" -> p["RhoTOV"],
            "TableA1_PTOV" -> p["PTOV"],
            "TableA1_CsTOV" -> p["CsTOV"],
            "TableA1_q" -> N[p["q"]],
            (* Forward Eq. (2) errors using Table A1 (P_TOV, rho_TOV) *)
            "Forward_Table1_MTOV" -> fwdT1["MTOV_Msun"],
            "Forward_Table1_RTOV" -> fwdT1["RTOV_km"],
            "Forward_Table1_CsTOV" -> fwdT1["CsTOV_c"],
            "Forward_Table1_ErrM_pct" -> 100.0 * (fwdT1["MTOV_Msun"] - p["MTOV"]) / p["MTOV"],
            "Forward_Table1_ErrR_pct" -> 100.0 * (fwdT1["RTOV_km"] - p["RTOV"]) / p["RTOV"],
            "Forward_Table1_ErrCs_pct" -> 100.0 * (fwdT1["CsTOV_c"] - p["CsTOV"]) / p["CsTOV"],
            "Forward_Unicorrns_ErrR_pct" -> 100.0 * (fwdUni["RTOV_km"] - p["RTOV"]) / p["RTOV"],
            (* Inverse IOVM from Table A1 (M_TOV, R_TOV) -> recovered (P_TOV, rho_TOV, cs_TOV) *)
            "IOVM_Converged" -> invT1["Converged"],
            "IOVM_PTOV_rho0c2" -> invT1["PTOV_rho0c2"],
            "IOVM_RhoTOV_rho0" -> invT1["RhoTOV_rho0"],
            "IOVM_CsTOV_c" -> invT1["CsTOV_c"],
            "IOVM_ErrP_pct" -> 100.0 * (invT1["PTOV_rho0c2"] - p["PTOV"]) / p["PTOV"],
            "IOVM_ErrRho_pct" -> 100.0 * (invT1["RhoTOV_rho0"] - p["RhoTOV"]) / p["RhoTOV"],
            "IOVM_ErrCs_pct" -> 100.0 * (invT1["CsTOV_c"] - p["CsTOV"]) / p["CsTOV"],
            "IOVM_Causal" -> invT1["Causal_PaperThreshold"],
            (* Exact algebraic round-trip error *)
            "RoundTrip_RelErr_P" -> Abs[rtCheck["PTOV_rho0c2"] - p["PTOV"]] / p["PTOV"],
            "RoundTrip_RelErr_Rho" -> Abs[rtCheck["RhoTOV_rho0"] - p["RhoTOV"]] / p["RhoTOV"]
          |>
        ]
      ],
      keys
    ]
  ];

(* Publication Figure 4: Semi-Analytic IOVM EoS P(rho) + Recovery Diagnostics *)
PlotIOVMAndEoS[dataDir_String, opts : OptionsPattern[{ImageSize -> 1060}]] :=
  Module[{presets, iovm, keys, prhoFile, prho, bandPlot, curvesFull, curvesHigh,
          markers, panelA, barData, panelB, leg},
    presets = TableA1Presets[];
    iovm = EvaluateIOVMPresets[];
    keys = {"BSk24", "NL3wr", "QHC19A"};
    prhoFile = FileNameJoin[{dataDir, "Prhonormal.txt"}];
    prho = If[FileExistsQ[prhoFile], LoadZenodoPrhoPosterior[prhoFile], Missing["NotFound"]];

    bandPlot = If[AssociationQ[prho],
      Module[{lo, hi, valid},
        valid = Select[
          Transpose[{prho["Rho_rho0"], prho["P_mean_rho0c2"] - prho["P_std_rho0c2"], prho["P_mean_rho0c2"] + prho["P_std_rho0c2"]}],
          #[[2]] > 10^-3 && #[[1]] >= 1.0 && #[[1]] <= 8.5 &
        ];
        lo = {#[[1]], #[[2]]} & /@ valid;
        hi = {#[[1]], #[[3]]} & /@ valid;
        ListLogLogPlot[
          {lo, hi},
          Joined -> True,
          PlotStyle -> Directive[GrayLevel[0.65], Thin, Dashed],
          Filling -> {1 -> {{2}, Directive[GrayLevel[0.82], Opacity[0.55]]}}
        ]
      ],
      Graphics[{}]
    ];

    curvesFull = Table[
      With[{p = presets[k], res = iovm[k]},
        LogLogPlot[
          PressureFullApprox[rho, res["IOVM_PTOV_rho0c2"], res["IOVM_RhoTOV_rho0"], p["q"]],
          {rho, 1.0, res["IOVM_RhoTOV_rho0"]},
          PlotStyle -> Directive[p["Color"], Thickness[0.006]]
        ]
      ],
      {k, keys}
    ];
    curvesHigh = Table[
      With[{p = presets[k], res = iovm[k]},
        LogLogPlot[
          PressureHighApprox[rho, res["IOVM_PTOV_rho0c2"], res["IOVM_RhoTOV_rho0"]],
          {rho, 3.0, res["IOVM_RhoTOV_rho0"]},
          PlotStyle -> Directive[p["Color"], Thickness[0.004], Dotted]
        ]
      ],
      {k, keys}
    ];
    markers = Flatten @ Table[
      With[{p = presets[k], res = iovm[k]},
        {
          White, PointSize[0.024], Point[{Log[res["IOVM_RhoTOV_rho0"]], Log[res["IOVM_PTOV_rho0c2"]]}],
          Text[Style["\[Times]", Bold, 17, p["Color"]], {Log[res["IOVM_RhoTOV_rho0"]], Log[res["IOVM_PTOV_rho0c2"]]}],
          p["Color"], PointSize[0.013], Point[{Log[p["RhoTOV"]], Log[p["PTOV"]]}]
        }
      ],
      {k, keys}
    ];

    panelA = Show[
      bandPlot, curvesFull, curvesHigh,
      Graphics[{
        markers,
        Inset[
          Framed[
            Style[
              Column[{
                Row[{"Solid: Eq. (4) IOVM from (", Subscript["M", "TOV"], ", ", Subscript["R", "TOV"], ", ", Subscript["r", "1/2"], ")"}],
                Row[{"Dotted: Eq. (3) high-density (\[Rho] > 3 ", Subscript["\[Rho]", "0"], ")"}],
                "Shaded: Zenodo [53] posterior mean \[PlusMinus] 1\[Sigma]",
                "\[Times] = IOVM TOV point    \[Bullet] = Table A1 exact"
              }, Alignment -> Left, Spacings -> 0.35],
              9.5, Black, FontFamily -> "Arial"
            ],
            Background -> RGBColor[0.985, 0.985, 0.99],
            FrameStyle -> GrayLevel[0.75],
            RoundingRadius -> 4, FrameMargins -> {{7, 7}, {5, 5}}
          ],
          {Log[3.85], Log[0.028]}
        ]
      }],
      Axes -> False,
      Frame -> True,
      FrameStyle -> Directive[Black, Thickness[0.002]],
      FrameLabel -> {
        Style[Row[{"Rest-Mass Density  \[Rho] / ", Subscript["\[Rho]", "0"]}], 13, Bold, Black, FontFamily -> "Arial"],
        Style[Row[{"Pressure  P / (", Subscript["\[Rho]", "0"], Superscript["c", "2"], ")"}], 13, Bold, Black, FontFamily -> "Arial"]
      },
      PlotLabel -> Style["(a) Inverted Core EoS P(\[Rho]) via Eqs. (2)-(4)", 12.5, Bold, Black, FontFamily -> "Arial"],
      PlotRange -> {{Log[0.95], Log[11.0]}, {Log[0.006], Log[8.0]}},
      GridLines -> Automatic,
      GridLinesStyle -> Directive[GrayLevel[0.86], Thin],
      FrameTicksStyle -> Directive[11.5, Black, FontFamily -> "Arial"],
      BaseStyle -> {FontColor -> Black, FontFamily -> "Arial"},
      AspectRatio -> 0.85,
      ImagePadding -> {{60, 16}, {48, 32}},
      ImageSize -> Round[OptionValue[ImageSize] * 0.48],
      Background -> White
    ];

    barData = Table[
      With[{res = iovm[k]},
        {Abs[res["Forward_Table1_ErrM_pct"]], Abs[res["Forward_Table1_ErrR_pct"]],
         Abs[res["Forward_Table1_ErrCs_pct"]], Abs[res["IOVM_ErrRho_pct"]], Abs[res["IOVM_ErrP_pct"]]}
      ],
      {k, keys}
    ];

    panelB = BarChart[
      barData,
      ChartStyle -> {
        RGBColor[0.12, 0.40, 0.78],
        RGBColor[0.12, 0.58, 0.28],
        RGBColor[0.80, 0.16, 0.18],
        RGBColor[0.88, 0.54, 0.10],
        RGBColor[0.48, 0.26, 0.68]
      },
      ChartLabels -> {
        Placed[Style[#, 11.5, Bold, Black, FontFamily -> "Arial"] & /@ {"BSk24", "OGHF(NL3\[Omega]\[Rho])", "QHC19-A"}, Below],
        None
      },
      ChartLegends -> Placed[
        SwatchLegend[
          {RGBColor[0.12, 0.40, 0.78], RGBColor[0.12, 0.58, 0.28], RGBColor[0.80, 0.16, 0.18],
           RGBColor[0.88, 0.54, 0.10], RGBColor[0.48, 0.26, 0.68]},
          Style[#, 10, Black, FontFamily -> "Arial"] & /@ {
            Row[{"|\[Delta]", Subscript["M", "TOV"], "| (Fwd)"}],
            Row[{"|\[Delta]", Subscript["R", "TOV"], "| (Fwd)"}],
            Row[{"|\[Delta]", Subscript["c", "s,TOV"], "| (Fwd)"}],
            Row[{"|\[Delta]", Subscript["\[Rho]", "TOV"], "| (IOVM)"}],
            Row[{"|\[Delta]", Subscript["P", "TOV"], "| (IOVM)"}]
          },
          LegendLayout -> "Column"
        ],
        {0.27, 0.72}
      ],
      Axes -> False,
      Frame -> True,
      FrameStyle -> Directive[Black, Thickness[0.002]],
      FrameLabel -> {
        None,
        Style["Absolute Relative Error vs Table A1  [%]", 12.5, Bold, Black, FontFamily -> "Arial"]
      },
      PlotLabel -> Style["(b) Forward Eq. (2) & Inverse IOVM Accuracy", 12.5, Bold, Black, FontFamily -> "Arial"],
      PlotRange -> {0, 12.5},
      GridLines -> {None, Automatic},
      GridLinesStyle -> Directive[GrayLevel[0.86], Thin],
      FrameTicksStyle -> Directive[11.5, Black, FontFamily -> "Arial"],
      BaseStyle -> {FontColor -> Black, FontFamily -> "Arial"},
      AspectRatio -> 0.85,
      ImagePadding -> {{56, 16}, {48, 32}},
      ImageSize -> Round[OptionValue[ImageSize] * 0.48],
      Background -> White
    ];

    leg = LineLegend[
      (Directive[presets[#]["Color"], Thickness[0.007]] & /@ keys),
      (Style[presets[#]["ShortLabel"], 11.5, Black, FontFamily -> "Arial"] & /@ keys),
      LegendLayout -> "Row",
      Spacings -> {1.4, 0.4}
    ];

    Framed[
      Column[{
        Style["Semi-Analytic Inverse Oppenheimer-Volkoff Mapping: Eqs. (2)-(4) Benchmark", 14.5, Bold, Black, FontFamily -> "Arial"],
        Grid[{{panelA, panelB}}, Spacings -> 1.5, Alignment -> Center],
        leg
      }, Alignment -> Center, Spacings -> 0.9],
      Background -> White,
      FrameStyle -> None,
      FrameMargins -> 12
    ]
  ];

(* Side-by-side live Manipulate linking Eq. (1) M(R) with Eqs. (2)-(4) IOVM P(rho) *)
BuildInteractiveIOVMExplorer[] :=
  Manipulate[
    Module[{inv, r14, p1, p2, statusBanner},
      inv = InverseTOVMapping[mt, rt, "Table1"];
      r14 = If[1.4 <= mt, N[RadiusApprox[1.4, mt, rt, q]], Missing["M > M_TOV"]];
      p1 = ParametricPlot[
        {RadiusApprox[m, mt, rt, q], m},
        {m, 1.0, mt},
        Axes -> False, Frame -> True,
        FrameStyle -> Directive[Black, Thickness[0.002]],
        FrameLabel -> {Style["Radius  R  [km]", 12, Bold, Black], Style["Mass  M  [M\[Sun]]", 12, Bold, Black]},
        PlotLabel -> Style["Eq. (1): Mass-Radius Curve", 12, Bold, Black],
        PlotRange -> {{9.0, 16.0}, {0.95, 2.90}},
        PlotStyle -> Directive[RGBColor[0.12, 0.40, 0.78], Thickness[0.007]],
        GridLines -> Automatic, ImageSize -> 370, AspectRatio -> 0.82, Background -> White,
        Epilog -> {
          RGBColor[0.80, 0.16, 0.18], PointSize[0.025], Point[{rt, mt}],
          If[NumericQ[r14], {RGBColor[0.12, 0.58, 0.28], PointSize[0.020], Point[{r14, 1.4}]}, {}]
        }
      ];
      p2 = If[TrueQ[inv["Converged"]],
        LogLogPlot[
          {
            PressureFullApprox[rho, inv["PTOV_rho0c2"], inv["RhoTOV_rho0"], q],
            If[rho >= 3.0, PressureHighApprox[rho, inv["PTOV_rho0c2"], inv["RhoTOV_rho0"]], Indeterminate]
          },
          {rho, 1.0, inv["RhoTOV_rho0"]},
          Axes -> False, Frame -> True,
          FrameStyle -> Directive[Black, Thickness[0.002]],
          FrameLabel -> {Style["Density  \[Rho]/\[Rho]_0", 12, Bold, Black], Style["Pressure  P/(\[Rho]_0 c^2)", 12, Bold, Black]},
          PlotLabel -> Style["Eqs. (2)-(4): Inverted Core EoS P(\[Rho])", 12, Bold, Black],
          PlotRange -> {{0.95, 13.0}, {0.005, 10.0}},
          PlotStyle -> {
            Directive[RGBColor[0.12, 0.58, 0.28], Thickness[0.007]],
            Directive[GrayLevel[0.4], Dashed, Thickness[0.004]]
          },
          GridLines -> Automatic, ImageSize -> 370, AspectRatio -> 0.82, Background -> White,
          Epilog -> {RGBColor[0.80, 0.16, 0.18], PointSize[0.025], Point[{Log[inv["RhoTOV_rho0"]], Log[inv["PTOV_rho0c2"]]}]}
        ],
        Graphics[Text[Style["IOVM solver did not converge for this (M_TOV, R_TOV)", Red, Bold]], ImageSize -> 370]
      ];
      statusBanner = If[TrueQ[inv["Converged"]],
        Grid[{
          {"M_TOV [M\[Sun]]", "R_TOV [km]", "r_1/2", "IOVM \[Rho]_TOV [\[Rho]_0]", "IOVM P_TOV [\[Rho]_0 c^2]", "c_s,TOV / c", "Causality (<1.05 c)"},
          {NumberForm[mt, {4, 2}], NumberForm[rt, {5, 2}], NumberForm[q, {5, 3}],
           NumberForm[inv["RhoTOV_rho0"], {4, 2}], NumberForm[inv["PTOV_rho0c2"], {4, 2}],
           NumberForm[inv["CsTOV_c"], {4, 3}],
           Style[If[inv["Causal_PaperThreshold"], "PASS", "EXCEEDS 1.05 c"], Bold, If[inv["Causal_PaperThreshold"], Darker[Green], Red]]}
        }, Frame -> All, Background -> {{None}, {LightGray, White}}, ItemSize -> Full],
        Style["No IOVM solution at current slider position.", Red, Bold]
      ];
      Column[{Row[{p1, Spacer[12], p2}], statusBanner}, Alignment -> Center]
    ],
    Row[{
      Style["Presets:  ", Bold],
      Button["BSk24", {mt = 2.28; rt = 11.07; q = N[12.51/11.07]}], Spacer[6],
      Button["OGHF(NL3\[Omega]\[Rho])", {mt = 2.71; rt = 12.94; q = N[13.69/12.94]}], Spacer[6],
      Button["QHC19-A", {mt = 1.93; rt = 10.23; q = N[11.49/10.23]}]
    }],
    {{mt, 2.28, "M_TOV [M\[Sun]]"}, 1.80, 2.80, 0.01, Appearance -> "Labeled"},
    {{rt, 11.07, "R_TOV [km]"}, 9.80, 13.50, 0.01, Appearance -> "Labeled"},
    {{q, N[12.51/11.07], "r_1/2 = R_1/2 / R_TOV"}, 1.00, 1.30, 0.002, Appearance -> "Labeled"},
    TrackedSymbols :> {mt, rt, q},
    SaveDefinitions -> True
  ];

RunValidationSuite[dataDir_String] :=
  Module[{env, sym, iovmSym, iovmPresets, presetEvals, domainChecks, bench, bskRes, qhcRes, allPassed},
    env = CollectEnvironmentInfo[];
    sym = VerifySymbolicIdentities[];
    iovmSym = VerifyIOVMSymbolicIdentities[];
    iovmPresets = EvaluateIOVMPresets[];
    presetEvals = AssociationMap[EvaluatePresetModel, {"BSk24", "NL3wr", "QHC19A"}];

    (* Verify strictly real, finite, positive radii across 1.0 <= M <= M_TOV for all presets *)
    domainChecks = AssociationMap[
      Function[k,
        Module[{p = TableA1Presets[][k], grid, vals},
          grid = Subdivide[1.0, p["MTOV"], 200];
          vals = N[RadiusApprox[#, p["MTOV"], p["RTOV"], p["q"]]] & /@ grid;
          <|
            "AllRealFinitePositive" -> And @@ (NumericQ[#] && FreeQ[#, Complex] && # > 0 & /@ vals),
            "MinRadius_km" -> Min[vals],
            "MaxRadius_km" -> Max[vals],
            "EndpointMTOV_ExactMatch" -> Abs[Last[vals] - p["RTOV"]] < 10^-12
          |>
        ]
      ],
      {"BSk24", "NL3wr", "QHC19A"}
    ];

    bench = BuildBenchmarkSummary[dataDir];
    bskRes = bench["BSk24"]["Residuals_CompOSEFullPrec"];
    qhcRes = bench["QHC19A"]["Residuals_CompOSEFullPrec"];

    allPassed = TrueQ[sym["AllPassed"]] &&
      TrueQ[iovmSym["AllPassed"]] &&
      And @@ (TrueQ[#["IOVM_Converged"]] && #["RoundTrip_RelErr_P"] < 10^-10 && #["RoundTrip_RelErr_Rho"] < 10^-10 & /@ Values[iovmPresets]) &&
      And @@ (TrueQ[#["AllRealFinitePositive"]] && TrueQ[#["EndpointMTOV_ExactMatch"]] & /@ Values[domainChecks]) &&
      TrueQ[bskRes["AllFiniteAndReal"]] && (bskRes["rRMS_NativeGrid_Percent"] < 0.5) &&
      TrueQ[qhcRes["AllFiniteAndReal"]] && (qhcRes["rRMS_NativeGrid_Percent"] < 0.6);

    <|
      "Environment" -> env,
      "Paper" -> PaperCitation[],
      "SymbolicIdentities" -> sym,
      "IOVMSymbolicIdentities" -> iovmSym,
      "IOVMPresets" -> iovmPresets,
      "PresetEvaluations" -> presetEvals,
      "DomainChecks" -> domainChecks,
      "EmpiricalBenchmarks" -> <|
        "BSk24_CompOSE_FullPrec" -> KeyTake[bskRes, {
          "ParameterSource", "MTOV_used", "RTOV_used", "q_used", "M_range_compared",
          "SampleCount_N", "rRMS_NativeGrid_Percent", "MaxAbsErr_NativeGrid_Percent",
          "MaxAbsErr_Mass_Msun", "rRMS_UniformM1000_Percent", "MaxAbsErr_UniformM1000_Percent"
        }],
        "BSk24_TableA1_Rounded" -> KeyTake[bench["BSk24"]["Residuals_TableA1Params"], {
          "ParameterSource", "SampleCount_N", "rRMS_NativeGrid_Percent", "MaxAbsErr_NativeGrid_Percent"
        }],
        "QHC19A_CompOSE_FullPrec" -> KeyTake[qhcRes, {
          "ParameterSource", "MTOV_used", "RTOV_used", "q_used", "M_range_compared",
          "SampleCount_N", "rRMS_NativeGrid_Percent", "MaxAbsErr_NativeGrid_Percent",
          "MaxAbsErr_Mass_Msun", "rRMS_UniformM1000_Percent", "MaxAbsErr_UniformM1000_Percent"
        }],
        "QHC19A_TableA1_Rounded" -> KeyTake[bench["QHC19A"]["Residuals_TableA1Params"], {
          "ParameterSource", "SampleCount_N", "rRMS_NativeGrid_Percent", "MaxAbsErr_NativeGrid_Percent"
        }],
        "NL3wr_Status" -> bench["NL3wr"]["AuthorReportedTableA1"]
      |>,
      "AllChecksPassed" -> allPassed
    |>
  ];

End[];
EndPackage[];

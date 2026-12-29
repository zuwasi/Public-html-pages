(* ::Package:: *)
(* MUnit VerificationTest suite for NeutronStarDemo *)

BeginTestSection["NeutronStarDemo Verification Suite"]

VerificationTest[
  NeutronStarDemo`UniversalFitConstantA,
  492/1000,
  TestID -> "Constant-A-ExactRational"
]

VerificationTest[
  Module[{mt, rt, q},
    FullSimplify[NeutronStarDemo`RadiusApprox[mt, mt, rt, q] == rt, mt > 0 && rt > 0]
  ],
  True,
  TestID -> "Symbolic-TOV-Boundary-Identity"
]

VerificationTest[
  Module[{mt, rt, q},
    FullSimplify[NeutronStarDemo`RadiusApprox[mt/2, mt, rt, q] == rt * q, mt > 0 && rt > 0]
  ],
  True,
  TestID -> "Symbolic-HalfMass-Identity-FixedA"
]

VerificationTest[
  Module[{mt, rt, q, aSym},
    FullSimplify[NeutronStarDemo`RadiusApprox[mt/2, mt, rt, q, aSym] == rt * q, mt > 0 && rt > 0]
  ],
  True,
  TestID -> "Symbolic-HalfMass-Identity-GeneralA"
]

VerificationTest[
  Module[{sym = NeutronStarDemo`VerifySymbolicIdentities[]},
    sym["AllPassed"]
  ],
  True,
  TestID -> "Symbolic-FullSuite-AllPassed"
]

VerificationTest[
  Module[{p = NeutronStarDemo`TableA1Presets[]["BSk24"]},
    Abs[N[NeutronStarDemo`RadiusApprox[p["MTOV"], p["MTOV"], p["RTOV"], p["q"]]] - 11.07] < 10^-12 &&
    Abs[N[NeutronStarDemo`RadiusApprox[p["MTOV"]/2, p["MTOV"], p["RTOV"], p["q"]]] - 12.51] < 10^-12
  ],
  True,
  TestID -> "Preset-BSk24-Endpoints"
]

VerificationTest[
  Module[{p = NeutronStarDemo`TableA1Presets[]["NL3wr"]},
    p["CoreType"] === "Hyperonic" &&
    p["MTOV"] == 2.71 && p["RTOV"] == 12.94 && p["Rhalf"] == 13.69 &&
    Abs[N[NeutronStarDemo`RadiusApprox[p["MTOV"], p["MTOV"], p["RTOV"], p["q"]]] - 12.94] < 10^-12 &&
    Abs[N[NeutronStarDemo`RadiusApprox[p["MTOV"]/2, p["MTOV"], p["RTOV"], p["q"]]] - 13.69] < 10^-12
  ],
  True,
  TestID -> "Preset-OGHF-NL3wr-Hyperonic-NotNucleonic"
]

VerificationTest[
  Module[{p = NeutronStarDemo`TableA1Presets[]["QHC19A"]},
    p["CoreType"] === "Hybrid" &&
    p["MTOV"] == 1.93 && (p["MTOV"]/2 < 1.0) &&
    Abs[N[NeutronStarDemo`RadiusApprox[p["MTOV"]/2, p["MTOV"], p["RTOV"], p["q"]]] - 11.49] < 10^-12
  ],
  True,
  TestID -> "Preset-QHC19A-HalfMass-Below1Msun-ExactIdentity"
]

VerificationTest[
  Module[{presets = NeutronStarDemo`TableA1Presets[], ok = True},
    Do[
      Module[{p = presets[k], vals},
        vals = N[NeutronStarDemo`RadiusApprox[#, p["MTOV"], p["RTOV"], p["q"]]] & /@ Subdivide[1.0, p["MTOV"], 200];
        If[!And @@ (NumericQ[#] && FreeQ[#, Complex] && # > 0 & /@ vals), ok = False];
      ],
      {k, {"BSk24", "NL3wr", "QHC19A"}}
    ];
    ok
  ],
  True,
  TestID -> "Domain-AllPresets-RealFinitePositive"
]

VerificationTest[
  Module[{rootDir = If[DirectoryQ[FileNameJoin[{Directory[], "data"}]], Directory[], DirectoryName[$InputFileName, 2]], dataDir, bsk, res},
    dataDir = FileNameJoin[{rootDir, "data"}];
    bsk = NeutronStarDemo`LoadCompOSEMRTable[FileNameJoin[{dataDir, "compose_BSK24_eos.mr"}]];
    res = NeutronStarDemo`ComputeEmpiricalResiduals[bsk, <|
      "SourceLabel" -> "CompOSE full-precision",
      "MTOV" -> bsk["MTOV_exact"],
      "RTOV" -> bsk["RTOV_exact"],
      "Rhalf" -> bsk["Rhalf_exact"],
      "q" -> bsk["q_exact"]
    |>];
    res["SampleCount_N"] == 139 && res["rRMS_NativeGrid_Percent"] < 0.25 && res["MaxAbsErr_NativeGrid_Percent"] < 0.40
  ],
  True,
  TestID -> "Empirical-CompOSE-BSk24-Residuals"
]

VerificationTest[
  Module[{rootDir = If[DirectoryQ[FileNameJoin[{Directory[], "data"}]], Directory[], DirectoryName[$InputFileName, 2]], dataDir, qhc, res},
    dataDir = FileNameJoin[{rootDir, "data"}];
    qhc = NeutronStarDemo`LoadCompOSEMRTable[FileNameJoin[{dataDir, "compose_QHC19A_eos.mr"}]];
    res = NeutronStarDemo`ComputeEmpiricalResiduals[qhc, <|
      "SourceLabel" -> "CompOSE full-precision",
      "MTOV" -> qhc["MTOV_exact"],
      "RTOV" -> qhc["RTOV_exact"],
      "Rhalf" -> qhc["Rhalf_exact"],
      "q" -> qhc["q_exact"]
    |>];
    res["SampleCount_N"] == 99 && res["rRMS_NativeGrid_Percent"] < 0.45 && res["MaxAbsErr_NativeGrid_Percent"] < 0.65
  ],
  True,
  TestID -> "Empirical-CompOSE-QHC19A-Residuals"
]

VerificationTest[
  Module[{sym = NeutronStarDemo`VerifyIOVMSymbolicIdentities[]},
    sym["AllPassed"]
  ],
  True,
  TestID -> "IOVM-Symbolic-Eqs2to4-AllPassed"
]

VerificationTest[
  Module[{iovm = NeutronStarDemo`EvaluateIOVMPresets[]},
    And @@ (TrueQ[#["IOVM_Converged"]] &&
      #["RoundTrip_RelErr_P"] < 10^-10 &&
      #["RoundTrip_RelErr_Rho"] < 10^-10 & /@ Values[iovm])
  ],
  True,
  TestID -> "IOVM-RoundTrip-Precision-AllPresets"
]

VerificationTest[
  Module[{iovm = NeutronStarDemo`EvaluateIOVMPresets[]},
    Abs[iovm["BSk24"]["Forward_Table1_ErrM_pct"]] < 0.5 &&
    Abs[iovm["BSk24"]["Forward_Table1_ErrR_pct"]] < 0.5 &&
    Abs[iovm["NL3wr"]["Forward_Table1_ErrM_pct"]] < 0.5 &&
    Abs[iovm["QHC19A"]["Forward_Table1_ErrM_pct"]] < 0.5
  ],
  True,
  TestID -> "IOVM-Forward-Eq2-TableA1-Agreement"
]

VerificationTest[
  Module[{p = NeutronStarDemo`TableA1Presets[]["BSk24"]},
    Abs[N[NeutronStarDemo`PressureFullApprox[p["RhoTOV"], p["PTOV"], p["RhoTOV"], p["q"]]] - p["PTOV"]] < 10^-12 &&
    N[NeutronStarDemo`PressureFullApprox[2.0, p["PTOV"], p["RhoTOV"], p["q"]]] <
      N[NeutronStarDemo`PressureHighApprox[2.0, p["PTOV"], p["RhoTOV"]]]
  ],
  True,
  TestID -> "IOVM-Eq3-Eq4-Boundary-And-LowDensitySuppression"
]

VerificationTest[
  Module[{rootDir = If[DirectoryQ[FileNameJoin[{Directory[], "data"}]], Directory[], DirectoryName[$InputFileName, 2]], prho},
    prho = NeutronStarDemo`LoadZenodoPrhoPosterior[FileNameJoin[{rootDir, "data", "Prhonormal.txt"}]];
    AssociationQ[prho] && prho["Rows"] > 400
  ],
  True,
  TestID -> "IOVM-Zenodo-Prhonormal-Load"
]

EndTestSection[]

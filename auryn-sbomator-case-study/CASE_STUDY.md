# Field Case Study: First Real Test of Auryn Code Graph on ESL SBOMator

**Date:** 28 November 2026  
**Author:** Daniel Liezrowice, CTO, ESL (Engineering Software Lab)  
**Target Repository:** `C:\1.4.14.04` (ESL SBOMator, 634 Python files, 63 Go files, 2 C++ files, 4 Bash scripts, 2 Dockerfiles, 1 CI workflow)  
**Auryn Graph:** `1_4_14_04-e96743ab` (FalkorDB on `localhost:6379`)  
**Feature Built:** `cve.now` merged vulnerability feed integration + `Databases -> cve.now Feed` Tkinter GUI tab + HTML report badges/summary + CLI `--no-cve-now` opt-out.

---

## Executive Summary

Instead of benchmarking Auryn on a synthetic toy repository, we ran it live while implementing a real cross-cutting feature in ESL SBOMator, where just five core touched files span **29,887 lines of Python** (`main_window.py` 15,595 lines, `rich_report_generator.py` 5,182 lines, `sbom_generator.py` 4,765 lines, `vulnerability_postprocess.py` 2,310 lines, `database_tabs.py` 2,035 lines).

Across **96 live MCP queries** on `1_4_14_04-e96743ab` (**2.64 seconds cumulative**, **11.9 ms median**, **121.0 ms p95**), Auryn proved highly effective as a structural map once deeply indexed: it prevented missing parallel pipelines, protected fail-closed ledger invariants, surfaced a non-obvious policy test that caught a real bug on the first test run, and pinpointed exact 20-line hooks inside a 15,595-line GUI file in ~30 ms.

At the same time, the field test exposed four concrete limitations that matter for real Python repositories: `fast` depth has zero incoming calls to non-`__init__` Python methods, subclass calls to inherited mixin methods (`self.<mixin_method>()`) are not resolved across `EXTENDS`, Python deep resync currently re-parses all 636 files (`0 cached`, ~5.4 minutes), and archived trees under `deployment/` introduce 111 ambiguous linkage warnings.

---

## 1. Indexing Baseline: Why `depth=fast` Was Not Enough

When the session began, `1_4_14_04-e96743ab` already existed in FalkorDB with 25,016 nodes and 53,330 edges, matching `HEAD` (`e4f3db0e7e`) and all 11 uncommitted Python files on disk. However, `python://1.4.14.04` was stuck at `depth: fast` because `.git\hooks\post-commit` invokes `auryn sync` without `--deep`, and `auryn sync` defaults to `--deep off`.

Running `python -m auryn sync --deep inline C:\1.4.14.04` took **377.14 s** total (`322.20 s` Jedi deep analysis across 634 `.py` files + `50.82 s` BGE embeddings for 868 nodes) and produced a decisive jump in Python call and type resolution:

| Metric | Fast (`depth=fast`) | Deep (`depth=deep` for Python) | Delta |
| --- | ---: | ---: | ---: |
| Graph nodes / edges | 25,016 / 53,330 | 25,912 / 69,972 | +896 / +16,642 (+31.2%) |
| Total `CALLS` edges (all languages) | 22,577 | 39,116 | +16,539 (+73.3%) |
| Python `CALLS` (`resolved` / `inferred`) | 6,226 / 0 | 7,301 / 3,565 | +1,075 / +3,565 |
| Non-`__init__` Python methods with callers | 0 / 2,418 (0.0%) | 1,446 / 2,439 (59.3%) | +1,446 methods (3,700 calls) |
| Python `Method -> Method` calls | 108 (constructors only) | 2,181 (1,816 inferred, 204 resolved, 161 ctor) | 20.2x |
| Python `Parameter` types (`inferred` / `unresolved`) | 0 / 6,693 (59.7%) | 4,509 / 2,251 (20.0%) | -66.4% unresolved |

### Ground-Truth Verification Against `rg`

| Probe Query | Fast | Deep | Ground Truth (`rg`) |
| --- | ---: | ---: | --- |
| `who_calls(SBOMGenerator.generate_sbom)` | 0 | 10 | CLI, GUI, monitoring (x2), 6 tests |
| `impact_of(SBOMGenerator.generate_sbom, upstream, d=3)` | 0 | 17 | Transitive caller blast radius |
| `callees(SBOMGenerator.generate_sbom)` | 47 (24 resolved) | 89 (59 resolved) | +35 resolved callees |
| `who_calls(SBOMGenerator.detect_project_type)` | 0 | 12 | 12 callers |
| `who_calls(enrich_sbom_bundled_libraries)` | 11 (tests only) | 13 (11 tests + 2 prod) | Matches `rg` 100% (`sbom_generator.py:2236`, `enhance_existing.py:97`) |

---

## 2. Query Latency Telemetry (`C:\Users\danie\.auryn\usage.jsonl`)

Across 96 MCP calls against `1_4_14_04-e96743ab`:

- **Total cumulative query time:** `2,642.9 ms` (`2.64 s`)
- **Median latency:** `11.9 ms` | **p95:** `121.0 ms` | **Max:** `242.5 ms` (`get_schema`)
- **Latency buckets:** `<10 ms`: 42 calls | `10-25 ms`: 24 calls | `25-50 ms`: 18 calls | `50-100 ms`: 7 calls | `100-250 ms`: 5 calls
- **Per-tool medians:** `run_cypher` 7.6 ms (61 calls), `who_calls` 11.9 ms (17 calls), `auryn_status` 14.0 ms (2 calls), `locate` 35.0 ms (6 calls), `impact_of` 43.3 ms (5 calls), `callees` 62.4 ms (3 calls).

---

## 3. Five Concrete Ways Auryn Improved Delivery

1. **Mapped 36 CVE modules and 26 mixin methods in ~40 ms:** Before reading large files, two Cypher queries gave every scanner class, mixin method, and line range across `src/`.
2. **Prevented missing parallel pipelines:** `who_calls` on `source_ledger.record_source` and `_crosscheck_with_osv` immediately surfaced `src/generators/enhance_existing.py` (desktop "Enhance Existing SBOM File" rescan path), `src/workflows/yocto_workflow.py`, and `src/monitoring/advisory_adapters.py`.
3. **Protected fail-closed source ledger invariants:** Tracing every consumer of `completed_sources`, `analysis_ran`, and `ensure_source_label` led directly to adding `source_ledger.CVE_NOW` outside `ECOSYSTEM_SOURCES` and skipping ledger writes when offline.
4. **Caught a policy regression on run #1:** Auryn flagged `tests/test_mythos_consistency.py` as coupled to `vulnerability_postprocess` and `_enrich_vulns_with_epss_and_kev`. Running it immediately caught `test_t00_5_no_new_datetime_now`, replacing `datetime.now(timezone.utc)` with `src.utils.clock.utc_now()`.
5. **Navigated 15,595-line `main_window.py` in ~30 ms:** One Cypher query on `src.ui.database_tabs` and `src.ui.main_window` returned `create_databases_tab` (lines 943-959), `_build_database_status_panel` (lines 981-1023), the `HalluSquat Feed` tab template, and `tests/test_database_update_ui_feedback.py`.

---

## 4. Feature Verification Summary (`cve.now` Integration)

- **Dedicated client & enrichment pass:** `src/scanners/cve_now_scanner.py` supporting `POST /api/v1/check` (9 PURL ecosystems, 50-package batches), `GET /api/v1/entries?ids=...` (non-registry CVEs), `GET /api/v1/stats` & `/api/v1/status` (GUI status), and `GET /api/v1/entries/<id>` (quick analyst lookup).
- **Zero double-counting:** Verified both in unit tests and live against `https://cve.now` (`requests==2.19.0`, `log4j-core==2.14.1`, `openssl==3.0.11-1~deb12u2`). `CVE-2018-18074` kept `source.name == "OSV"` and `count == 1` while gaining `cve.now` corroboration metadata and link.
- **Automated tests:** `165 passed, 2 skipped` across 7 local pytest suites (`tests/test_cve_now_scanner.py` 12, `tests/test_cve_coverage_fail_closed.py` 56 + 1 skipped, `tests/specific/test_p1_fixes.py` 54 + 1 skipped, `test_monitoring.py` 25, `test_system_cve_suppression.py` 7, `tests/test_mythos_consistency.py` 9, `tests/test_database_update_ui_feedback.py` 2), plus GitHub CI run `46195046715` on commit `6c3e8cb` (`47` regression + `24` AI agent checks = `71 / 71` passed).
- **Visual UI verification:** Both Playwright HTML report renders and live Tkinter `Databases -> cve.now Feed` captures were inspected with `view_media`; a right-edge text truncation bug in the first Tkinter render was fixed with dynamic `<Configure>` wrapping and re-verified clean.

---

## 5. Honest Limitations Observed

1. **Git hook defaults to `--deep off`:** Without `--deep background`, commits keep Python shallow (`0` non-`__init__` method callers).
2. **Python subclass mixin `self.<method>()` gap:** Auryn stores `SBOMGenerator -[:EXTENDS]-> VulnerabilityPostprocessMixin` and resolves external calls (`enhance_sbom_data -> generator._crosscheck_with_cve_now`), but misses `self._crosscheck_with_osv()` / `self._crosscheck_with_cve_now()` inside `SBOMGenerator.generate_sbom`. One `rg` confirmation was needed.
3. **No incremental Python deep caching yet:** Editing 9 Python files triggered a full 636-file re-parse (`636 parsed, 0 cached`, `227.4 s` Jedi + `74.6 s` embeddings = `322.05 s`), unlike fast-phase Go (`63 cached`) and Bash (`4 cached`).
4. **Archived duplicate directories + CLI totals display:** `deployment/UPDATE_v1.1/src` and `UPDATE_v1.2/src` produced 111 ambiguous linkage warnings, and `auryn sync --deep inline` printed fast-phase `+0/-0` totals in its final summary line when only deep added edges.

---

## 6. Verdict & Recommendations

Auryn plus `rg` is clearly stronger than either tool alone on large Python codebases: Auryn handles cross-module architecture, blast-radius discovery, and test coupling in ~12 ms per query, while `rg` remains the fast ground-truth check for dynamic Python dispatch and string keys. For teams deploying Auryn on large Python repositories, three immediate improvements unlock most of the remaining friction: exclude archived snapshot directories, run `--deep background` on commits, and add file-level incremental caching plus mixin-inherited `self` dispatch in Auryn's Python deep pass.

---

## 7. Management Summary (Slide 11)

| Measured Dimension | Before (Fast pass) | With Auryn Deep Graph |
|---|---:|---:|
| Method caller visibility (of 2,439 non-`__init__` Python methods) | 0.0% (0 callers) | 59.3% (1,446 methods, 3,700 incoming calls) |
| Known Python parameter types (of 11,282 parameters) | 40.3% (4,520) | 80.0% (9,031, -66.4% unresolved) |
| Probed core entry-point callers (`generate_sbom`, `detect_project_type`, `enrich` prod) | 0.0% (0 / 24) | 100% (24 / 24 verified vs `rg`) |
| Live structural queries answered in under 50 ms (`n = 96`) | N/A | 87.5% (11.9 ms median, 2.64 s total) |

- **Risk prevented:** Caught the parallel `enhance_existing.py` pipeline, preserved fail-closed `source_ledger` compliance guarantees, and surfaced `tests/test_mythos_consistency.py` before commit (`165` passed / `2` skipped locally across 7 pytest suites; `71 / 71` GitHub CI checks green).
- **Bottom line for adoption:** Worth adopting on large legacy repositories when indexed with `--deep` per milestone and paired with `rg` for dynamic mixin `self.m()` calls; do not run Python repositories on `fast` mode alone.

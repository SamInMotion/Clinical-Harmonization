# MANIFEST — Clinical Harmonization Project

**Version:** 0.5.0  
**Created:** 2026-10-07  
**Last updated:** 2026-10-13  

---

## Current-state correction — 2026-10-13

The active implementation is EXP-010, evaluated by EXP-011.

- Production extractor: dictionary word-boundary strategy from EXP-009.
- Verified base-dictionary test baseline: EXP-008.
- Active harmonization vocabulary: 29 concepts (17 drugs, 11 conditions, 1 observation).
- Active pipeline output: 6,338 extracted occurrences; 651 mapped; 5,687 unmapped.
- Mapping rate over extracted occurrences: 10.3%.
- EXP-009 word-boundary extraction: precision 0.8861, recall 0.5641, F1 0.6893.
- EXP-008 base-dictionary extraction: precision 0.7981, recall 0.5642, F1 0.6611.
- Current mapping result: mapping precision 0.9662; vocabulary recall 0.9722.
- Dashboard: implemented at `src/pipeline/build_dashboard.py`; generated HTML remains uncommitted.

The current authoritative hybrid result is EXP-014A:

- Threshold selected on BC5CDR development set only: 0.95.
- Frozen hybrid test result: P 0.7609, R 0.7719, F1 0.7664.
- The hybrid is not promoted to production. EXP-014B and EXP-014D analyzed its false positives. EXP-014C union-span (P 0.7806, R 0.7904, F1 0.7854) is the best evaluated configuration, but its design followed test-set error analysis, so that figure is not a blind estimate.

EXP-013 remains an exploratory test-set threshold sweep. Its results must not be presented as independently selected operating points.

**Attribution correction:** EXP-004 was the PubMedBERT tiny-overfit preflight. It did not produce a dictionary extraction result. Earlier documentation incorrectly attributed the EXP-009 word-boundary result to EXP-004.

Earlier E01–E06 entries and historical results remain provenance. They are not deleted.

---

## Data Sources

| ID | Source | Description | License | Location | Status |
|----|--------|-------------|---------|----------|--------|
| D01 | BioCreative V CDR | BC5CDR corpus (1,500 PubMed abstracts, chemical/disease annotations) | CC-BY 3.0 | `data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/` | Downloaded locally; not committed |
| D02 | SNOMED-CT | Clinical terminology | IHTSDO | `data/terminology/snomed/` | Not used by EXP-010 |
| D03 | ICD-10-CM | Diagnosis codes | CDC/NCHS | `data/terminology/icd10cm/` | Not used by EXP-010 |
| D04 | RxNorm | Drug terminology | NLM | `data/terminology/rxnorm/` | Not used by EXP-010 |
| D05 | LOINC | Laboratory terminology | Regenstrief | `data/terminology/loinc/` | Not used by EXP-010 |
| D06 | Synthetic FHIR | Synthetic patient records | Generated | `data/synthetic_fhir/` | Not created |
| D07 | Base BC5CDR dictionary | Dictionary built from BC5CDR training annotations | Project artifact; redistribution status to confirm | `data/terminology/bc5cdr_dictionary.json` | Implemented |
| D08 | Abbreviation-expanded dictionary | Base dictionary plus training-derived acronym aliases | Project artifact; redistribution status to confirm | `data/terminology/bc5cdr_dictionary_abbreviation_expanded.json` | Evaluated negative result |
| D09 | OMOP exercise vocabulary | 29-concept controlled vocabulary | Externally supplied; redistribution status unverified | `data/terminology/omop_exercise_vocabulary.json` | Implemented; release audit required |

---

## Documentation

| ID | Document | Purpose | Status |
|----|----------|---------|--------|
| DOC01 | `docs/PROJECT_CLOSEOUT.md` | Project closeout and claims boundary | Requires update to EXP-014A |
| DOC02 | `docs/PROJECT_STATE.md` | Canonical current-state register | Requires update to EXP-014A |
| DOC03 | `docs/experiments/` | Experiment records and provenance | Requires EXP-014A record |
| DOC04 | `docs/sessions/` | Session logs | Updated |
| DOC05 | `docs/decisions/` | Architecture decision records | Partial |
| DOC06 | `docs/architecture.md` | Pipeline architecture and data flow | Not created |
| DOC07 | `docs/evaluation_protocol.md` | Evaluation metrics and error taxonomy | Requires reconciliation |
| DOC08 | `docs/terminology_versions.md` | Terminology releases used | Not created |

---

## Scripts

| ID | Script | Purpose | Status |
|----|--------|---------|--------|
| S01 | `src/ner/load_bc5cdr.py` | Load BC5CDR corpus from BioC XML | Complete; preserves all annotation locations |
| S02 | `src/ner/dictionary_baseline.py` | Dictionary construction and span extraction | Complete |
| S03 | `src/ner/abbreviation_expansion.py` | Build acronym aliases from training data | Complete; evaluated negative result |
| S04 | `src/ner/evaluate_dictionary_exp008.py` | Base-dictionary test-set evaluation | Complete |
| S05 | `src/ner/evaluate_development_comparison.py` | Compare base and abbreviation-expanded dictionaries | Complete |
| S06 | `src/ner/transformer_ner.py` | Fine-tune PubMedBERT for BC5CDR NER | Complete for evaluated training run |
| S07 | `src/ner/evaluate_pubmedbert_exp007.py` | Evaluate PubMedBERT checkpoint | Complete for epoch-3 checkpoint |
| S08 | `src/ner/analyze_false_negatives.py` | Analyze extractor false negatives | Complete |
| S09 | `src/ner/analyze_partial_overlaps.py` | Analyze partial span overlaps | Complete |
| S10 | `src/pipeline/run_harmonization.py` | End-to-end EXP-010 extraction, harmonization, and routing | Complete |
| S11 | `src/pipeline/build_dashboard.py` | Static HTML dashboard from harmonized records | Complete |
| S12 | `src/evaluation/evaluate_mapping_quality.py` | EXP-011 mapping-quality evaluation | Complete |
| S13 | `src/evaluation/diagnose_unsupported_mappings.py` | Diagnose unsupported mappings | Complete |
| S14 | `src/evaluation/inspect_unsupported_mappings.py` | Inspect unsupported mapping records | Complete |
| S15 | `src/pipeline/compare_exp009_exp010.py` | Compare EXP-009 and EXP-010 outputs | Complete |
| S16 | `src/evaluation/error_decomposition.py` | Earlier error-decomposition workflow | Superseded for current reporting |
| S17 | `src/evaluation/export_exp012_predictions.py` | Export test-set gold, dictionary, and PubMedBERT predictions with confidence | Complete |
| S18 | `src/evaluation/evaluate_hybrid_extraction.py` | EXP-012 unthresholded hybrid evaluation | Complete |
| S19 | `src/evaluation/evaluate_hybrid_confidence.py` | EXP-013 exploratory test-set confidence-threshold sweep | Complete; exploratory |
| S20 | `src/evaluation/export_exp014a_development_predictions.py` | Export development-set gold, dictionary, and PubMedBERT predictions with confidence | Complete |
| S21 | `src/evaluation/evaluate_exp014a_development_threshold_sweep.py` | Development-only threshold selection | Complete |
| S22 | `src/evaluation/evaluate_exp014a_frozen_test_hybrid.py` | Final frozen-threshold test evaluation | Complete |
| S23 | `src/evaluation/analyze_exp014b_hybrid_false_positives.py` | Analyze false positives from the EXP-014A frozen hybrid extractor | Registered 2026-12-23; in reproduction script |
| S24 | `src/evaluation/evaluate_exp014c_development_span_reconciliation.py` | Evaluate span-reconciliation strategies for the EXP-014A hybrid extractor (development set) | Registered 2026-12-23; in reproduction script |
| S25 | `src/evaluation/evaluate_exp014c_frozen_test_span_reconciliation.py` | Evaluate the EXP-014C frozen union-span strategy on test data | Registered 2026-12-23; in reproduction script |
| S26 | `src/evaluation/analyze_exp014d_union_span_false_positives.py` | Analyze false positives from the EXP-014C frozen union-span hybrid | Registered 2026-12-23; in reproduction script |
| S27 | `src/ner/train_pubmedbert.py` | Full PubMedBERT fine-tuning for BC5CDR NER; writes the training log dated 2026-10-11 alongside the epoch-3 checkpoint | Registered 2026-12-23; not in reproduction script |
| S28 | `src/ner/training_feasibility.py` | EXP-005: estimate PubMedBERT fine-tuning feasibility on CPU | Registered 2026-12-23 |
| S29 | `src/ner/overfit_preflight.py` | EXP-004: tiny CPU overfit preflight for BC5CDR transformer NER | Registered 2026-12-23 |
| S30 | `src/ner/evaluate_transformer.py` | Evaluation script for transformer NER | Registered 2026-12-23 |
| S31 | `src/ner/model_access_probe.py` | Check whether candidate biomedical transformer models are accessible | Registered 2026-12-23 |
| S32 | `src/ner/inspect_development_data.py` | Inspect development-set data (no docstring in the file) | Registered 2026-12-23 |
| S33 | `src/ner/scispacy_ner.py` | Use scispaCy biomedical NER for BC5CDR | Registered 2026-12-23; see requirements finding CH-32 |
| S34 | `src/ner/gold_spans.py` | Shared gold-span extraction for BC5CDR BioC annotations | Registered 2026-12-23 |
| S35 | `src/ner/evaluate_ner.py` | Evaluate dictionary-based NER baseline on BC5CDR | Registered 2026-12-23 |
| S36 | `src/ner/debug_errors.py` | Debug dictionary baseline errors | Registered 2026-12-23 |
| S37 | `src/pipeline/evaluate_lexical_strategies.py` | Compare dictionary extraction strategies against BC5CDR test gold (EXP-009) | Registered 2026-12-23 |
| S38 | `src/pipeline/diagnose_extraction_difference.py` | Diagnose why EXP-009 extracts more occurrences than the submitted MVP | Registered 2026-12-23 |
| S39 | `src/linking/entity_linking.py` | Entity linking for BC5CDR against a small hard-coded terminology | Gate C-2 chain; historical; not in reproduction script |
| S40 | `src/mapping/omop_routing.py` | OMOP domain routing for BC5CDR | Gate C-2 chain; historical; not in reproduction script |
| S41 | `src/mapping/fhir_transform.py` | FHIR representation for BC5CDR; output is not conformance-tested | Gate C-2 chain; historical; not in reproduction script |
| S42 | `src/evaluation/audit_exp014a_documentation.py` | Audit documentation for consistent EXP-014A evidence claims | Registered 2026-12-23 |
| S43 | `src/evaluation/audit_hybrid_experiment_records.py` | Audit EXP-012 and EXP-013 experiment records for correct status labels | Registered 2026-12-23 |
| S44 | `src/evaluation/audit_release_artifacts.py` | Audit tracked repository artifacts for public-release and provenance risks | Registered 2026-12-23 |

Tests: `tests/golden/` holds four modules (`test_bioc_locations.py`, `test_gold_spans.py`, `test_ner.py`, `test_transformer_bio_locations.py`) with 11 tests.

---

## Build and Continuous Integration

| ID | Path | Purpose | Status |
|----|------|---------|--------|
| B01 | `LICENSE` | MIT License for the code only; data and terminology resources are governed by their own terms (see P12) | Added 2026-12-24 |
| B02 | `requirements.txt` | Runtime dependencies (torch, transformers, numpy, seqeval) pinned to the tested versions | Verified in a fresh virtual environment 2026-12-23 |
| B03 | `requirements-dev.txt` | Runtime dependencies plus pytest | 11 tests pass in a fresh virtual environment; first continuous-integration run passed 2026-12-24 |
| B04 | `requirements-optional.txt` | spaCy for the scispaCy baseline | Not verified; spaCy is not installed in the tested environment |
| B05 | `constraints.txt` | Versions resolved from `requirements-dev.txt` for continuous integration | Resolved 2026-12-24 on Windows with Python 3.14.4; used by the workflow |
| B06 | `.gitattributes` | Keeps shell scripts on LF line endings | Added 2026-12-24 |
| B07 | `.github/workflows/ci.yml` | Runs the golden tests and the three audit scripts on every push to `master` and on pull requests | First run passed 2026-12-24 |

## Experiments

| ID | Experiment | Research question | Status |
|----|------------|-------------------|--------|
| E01 | Dictionary baseline NER | How accurately can dictionary methods extract chemicals/diseases? | Superseded by EXP-008 and EXP-009 |
| E02 | Transformer NER | Does a fine-tuned biomedical transformer improve extraction? | EXP-007 completed for epoch-3 checkpoint |
| E03 | Vocabulary coverage | How much of the gold entity set can a controlled vocabulary represent? | EXP-010/011 completed for 29-concept vocabulary |
| E04 | Matching strategies | How do exact, lexical, fuzzy, and semantic retrieval compare? | Partially addressed by EXP-009 lexical strategies |
| E05 | Forced vs abstaining | What is the cost of forcing every entity to map? | Partially addressed; EXP-010 uses abstention |
| E06 | Domain constraints | How many errors does domain filtering prevent? | Partially addressed; EXP-010 uses domain-safe routing |
| EXP-004 | PubMedBERT tiny-overfit preflight | Can the transformer training path overfit a tiny controlled sample? | Complete |
| EXP-005 | PubMedBERT training feasibility | Is transformer fine-tuning feasible in the available environment? | Complete |
| EXP-006 | PubMedBERT fine-tuning | Can PubMedBERT be fine-tuned on BC5CDR? | Complete |
| EXP-007 | PubMedBERT evaluation | What is span-level transformer performance on the BC5CDR test set? | Complete for epoch-3 checkpoint |
| EXP-008 | Base-dictionary evaluation | What is the location-level performance of the base dictionary? | Complete |
| EXP-009 | Lexical strategy comparison | Which lexical matching strategy best supports extraction? | Complete |
| EXP-010 | Controlled harmonization and routing | How many mentions map, route, or remain unmapped? | Complete |
| EXP-011 | Mapping-quality evaluation | Are produced mappings supported by gold spans, types, and controlled variants? | Complete |
| EXP-012 | Hybrid extraction evaluation | Does adding non-overlapping transformer predictions improve the dictionary extractor? | Complete |
| EXP-013 | Confidence-threshold sweep | Can confidence filtering improve the hybrid precision-recall balance? | Complete; exploratory test-set model selection |
| EXP-014A | Development threshold selection and frozen test evaluation | Can a hybrid threshold be selected without test-set leakage and evaluated once on test data? | Complete; authoritative hybrid evaluation |
| EXP-014B | Hybrid false-positive analysis | Are the frozen hybrid’s added false positives understandable, bounded, and safe for downstream harmonization? | Complete; hybrid not promoted as-is |
| EXP-014C | Span reconciliation and frozen test evaluation | Can span reconciliation reduce same-type boundary mismatch errors identified in EXP-014B while preserving recall? | Complete; strategy design followed test-set error analysis; best evaluated, not promoted |
| EXP-014D | Union-span hybrid false-positive analysis | Does union-span reconciliation reduce false positives without introducing a new dominant error class? | Complete; union-span retained as best evaluated, not promoted |

---

## Results: Biomedical Entity Extraction

### Correction notice — 2026-10-08

The original dictionary NER result of **F1 = 0.0966 was INVALID**.

- Gold annotations used document-global offsets.
- Predictions used passage-local offsets.
- The evaluator compared these coordinate systems directly, producing systematic false negatives.

The loader and evaluation logic were corrected so that gold annotations and predictions use consistent document-level offsets in current export and hybrid evaluation workflows. The invalid result is retained only as provenance.

---

### Attribution correction — 2026-10-13

EXP-004 was the **PubMedBERT tiny-overfit preflight**. It did not produce a dictionary extraction result.

The extraction metrics below—

- precision 0.8861;
- recall 0.5641;
- F1 0.6893—

belong to **EXP-009’s word-boundary lexical strategy**, not EXP-004.

---

### Verified base-dictionary baseline: EXP-008

**Status:** Verified dictionary baseline  
**Date:** 2026-10-12  
**Dictionary:** `data/terminology/bc5cdr_dictionary.json`  
**Test set:** BC5CDR test set; 500 documents  
**Gold denominator:** 9,956 location-level gold entities  
**Matching:** Exact document-level character span and entity type  
**Predicted entities:** 7,038

| Metric | Value |
|---|---:|
| Precision | 0.7981 |
| Recall | 0.5642 |
| F1 | 0.6611 |
| True positives | 5,617 |
| False positives | 1,421 |
| False negatives | 4,339 |

| Entity type | Precision | Recall | F1 | TP | FP | FN |
|---|---:|---:|---:|---:|---:|---:|
| Chemicals | 0.8103 | 0.5380 | 0.6466 | 2,904 | 680 | 2,494 |
| Diseases | 0.7855 | 0.5952 | 0.6772 | 2,713 | 741 | 1,845 |

---

### Current word-boundary result: EXP-009

**Status:** Current extraction strategy used by EXP-010  
**Strategy:** Dictionary word-boundary matching  
**Gold denominator:** 9,956 gold entities  
**Predicted entities:** 6,338  
**True positives:** 5,616  
**False positives:** 722  
**False negatives:** 4,340  

| Metric | Value |
|---|---:|
| Precision | 0.8861 |
| Recall | 0.5641 |
| F1 | 0.6893 |

Word-boundary matching removed 700 substring false positives and lost one true positive relative to substring matching.

---

### Alternative extractor: EXP-007 PubMedBERT

**Status:** Evaluated alternative; not the production extractor  
**Model:** PubMedBERT, epoch-3 checkpoint  
**Test set:** BC5CDR test set  
**Gold denominator:** 9,956 gold entities  
**Predicted entities:** 13,316  

| Extractor | Predicted | True positives | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|
| EXP-009 word-boundary dictionary | 6,338 | 5,616 | 0.8861 | 0.5641 | 0.6893 |
| PubMedBERT epoch 3 | 13,316 | 7,290 | 0.5475 | 0.7322 | 0.6265 |

PubMedBERT improved recall but reduced precision. The dictionary word-boundary extractor remains the production extractor because it is deterministic, auditable, and better aligned with controlled-vocabulary mapping.

---

### Abbreviation expansion: evaluated negative result

**Status:** Evaluated negative result  
**Dataset:** BC5CDR development set  
**Gold spans:** 9,816  
**Evaluation policy:** Location-level, type-aware exact-span matching

| Metric | Base dictionary | Expanded dictionary | Difference |
|---|---:|---:|---:|
| Precision | 0.8158 | 0.7390 | -0.0768 |
| Recall | 0.5847 | 0.5934 | +0.0088 |
| F1 | 0.6812 | 0.6583 | -0.0229 |
| True positives | 5,728 | 5,814 | +86 |
| False positives | 1,293 | 2,053 | +760 |
| False negatives | 4,069 | 3,983 | -86 |
| Predicted entities | 7,021 | 7,867 | +846 |

Abbreviation expansion is retained as provenance and an evaluated negative result. It is not used as the production extractor.

---

## Hybrid extraction results

### EXP-012: unthresholded hybrid

**Status:** Complete  
**Input:** BC5CDR test set  
**Rule:** Retain dictionary predictions; add non-overlapping same-type PubMedBERT predictions.

| System | Predicted | TP | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|
| Base dictionary | 7,038 | 5,617 | 0.7981 | 0.5642 | 0.6611 |
| PubMedBERT only | 13,316 | 7,290 | 0.5475 | 0.7322 | 0.6265 |
| Hybrid union | 12,834 | 8,121 | 0.6328 | 0.8157 | 0.7127 |

### EXP-013: exploratory test-set threshold sweep

**Status:** Complete; exploratory test-set model selection  
**Input:** BC5CDR test set  
**Confidence:** Maximum predicted-class softmax probability among tokens overlapping the predicted span.

| Threshold | PubMedBERT added | Precision | Recall | F1 |
|---:|---:|---:|---:|---:|
| Dictionary baseline | — | 0.7981 | 0.5642 | 0.6611 |
| 0.90 | 3,876 | 0.7227 | 0.7923 | 0.7559 |
| 0.95 | 3,062 | 0.7609 | 0.7719 | 0.7664 |
| 0.97 | 2,307 | 0.7880 | 0.7397 | 0.7631 |
| 0.98 | 1,756 | 0.8044 | 0.7105 | 0.7546 |
| 0.99 | 945 | 0.8072 | 0.6472 | 0.7184 |

Because the threshold was selected using test-set F1, EXP-013 does not provide an independent final estimate. It is retained as exploratory provenance.

### EXP-014A: authoritative frozen hybrid evaluation

**Status:** Complete; authoritative hybrid evaluation  
**Threshold-selection split:** BC5CDR development set  
**Final-evaluation split:** BC5CDR test set  
**Frozen threshold:** 0.95  
**Selection rule:** Maximum development F1; ties broken by higher precision.

Development selection:

| Threshold | PubMedBERT added | Precision | Recall | F1 |
|---:|---:|---:|---:|---:|
| **0.95** | **2,869** | **0.7660** | **0.7733** | **0.7696** |

Final test evaluation:

| System | Predicted | TP | FP | FN | Precision | Recall | F1 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Dictionary | 7,038 | 5,617 | 1,421 | 4,339 | 0.7981 | 0.5642 | 0.6611 |
| PubMedBERT epoch 3 | 13,316 | 7,290 | 6,026 | 2,666 | 0.5475 | 0.7322 | 0.6265 |
| Frozen hybrid, threshold 0.95 | 10,100 | 7,685 | 2,415 | 2,271 | 0.7609 | 0.7719 | 0.7664 |

---

### EXP-014B to EXP-014D: false-positive analysis and span reconciliation

- EXP-014B (test-set analysis of the 0.95 hybrid): 716 of 994 transformer-added false positives are same-type partial overlaps (72%); 118 occur at confidence 0.99 or above.
- EXP-014C (strategy selected on the development set; candidates motivated by EXP-014B): union-span test result P 0.7806, R 0.7904, F1 0.7854 (TP 7,869, FP 2,212, FN 2,087). Not a blind estimate.
- EXP-014D (analysis of the union-span hybrid): 2,212 false positives (844 dictionary-origin, 994 PubMedBERT-added, 374 reconciled-union); 355 of the 374 reconciled-union false positives partially overlap gold.
- Decision: neither hybrid is promoted.

## Harmonization and mapping results

### EXP-010: controlled harmonization and routing

| Measure | Result |
|---|---:|
| Extracted occurrences | 6,338 |
| Mapped occurrences | 651 |
| Unmapped occurrences | 5,687 |
| Mapping rate over extracted occurrences | 10.3% |
| Routed to `drug_exposure` | 371 |
| Routed to `condition_occurrence` | 280 |
| Not routed | 5,687 |

The 10.3% figure is a mapping rate over extracted occurrences, not vocabulary coverage or end-to-end correctness.

### EXP-011: mapping quality

| Measure | Result |
|---|---:|
| Mapped records | 651 |
| Gold-supported mappings | 629 |
| Unsupported mappings | 22 |
| Mapping precision | 0.9662 |
| Vocabulary-representable gold entities | 647 |
| Vocabulary-representable mapped entities | 629 |
| Vocabulary recall | 0.9722 |

Gold-supported means that the mapped record matches a gold entity’s document-level span and type, and its mapped concept matches the normalized gold mention or a controlled variant. This does not establish semantic equivalence to an OMOP concept.

---

## Historical results

### One-location representation

**Status:** SUPERSEDED  
**Date:** 2026-10-08  
**Gold denominator:** 9,928 annotation records  
**Matching:** Exact span; document, passage type, offset, and length; entity type excluded  

| Metric | Value |
|---|---:|
| Precision | 0.7970 |
| Recall | 0.5653 |
| F1 | 0.6614 |

### Gate C-2 base-dictionary baseline

**Status:** Historical baseline; retained as provenance  
**Date:** 2026-10-10  
**Gold denominator:** 9,956 unique location-level gold spans (9,965 location records before removing 9 duplicate records; corrected 2026-12-23, the metrics below match 9,956)  
**Predicted entities:** 7,038  

| Metric | Value |
|---|---:|
| Precision | 0.7981 |
| Recall | 0.5642 |
| F1 | 0.6611 |

### End-to-end survival

**Status:** INVALID AS A CORRECTNESS METRIC  
**Value:** 7.9%  
**Reason:** Raw count ratio with no gold-to-standardized-concept verification.

---

## Provenance Notes

- **P01:** BC5CDR downloaded from Hugging Face (`bigbio/bc5cdr`) on 2026-10-07.
- **P02:** Base dictionary built from BC5CDR training-set annotations.
- **P03:** Abbreviation aliases derived only from training-set text and annotations.
- **P04:** Loader preserves all BioC annotation locations and distinguishes document-level from passage-local offsets.
- **P05:** EXP-008 evaluates the base dictionary on 9,956 test-set gold entities.
- **P06:** EXP-009 evaluates lexical strategies; its word-boundary strategy is used by EXP-010.
- **P07:** Abbreviation expansion reduced development-set F1 and is retained as a negative result.
- **P08:** No restricted clinical data will be committed to this repository.
- **P09:** EXP-004 was a PubMedBERT tiny-overfit preflight, not a dictionary evaluation.
- **P10:** EXP-013 selected its threshold on the BC5CDR test set and is therefore exploratory.
- **P11:** EXP-014A selected threshold 0.95 on the development set and evaluated the frozen configuration once on the test set.
- **P12:** The BC5CDR corpus README carries a public domain notice that places no restriction on use or reproduction and asks that the authors be cited, so the BC5CDR-derived dictionaries are redistributed with that citation. The externally supplied OMOP exercise vocabulary is not distributed in the current tree.
- **P13:** In the BC5CDR training set, one annotation (passage 15863244) has a source offset two characters early, so its slice differs from its annotation text. All other single-location annotations in the three splits reproduce their text exactly, and every location of the multi-location annotations is contained in its annotation text.
- **P14:** In EXP-010, `mapping_method` holds one value for all 651 mapped records. By mention text, 111 of them are variant matches, which the output does not distinguish from exact-form matches.

---

## Verification Status

| Check | Status | Notes |
|-------|--------|-------|
| BC5CDR data downloaded | ✅ Complete | Corpus available locally; raw corpus is not committed. |
| Environment set up | ✅ Complete | `.venv/` exists; use `.venv/Scripts/python.exe` until shell activation is verified. |
| BioC loader location handling | ✅ Complete | All annotation locations are preserved; offset conventions documented. |
| Base-dictionary extraction | ✅ Complete | EXP-008: P 0.7981, R 0.5642, F1 0.6611. |
| Word-boundary extraction | ✅ Complete | EXP-009: P 0.8861, R 0.5641, F1 0.6893. |
| Abbreviation expansion | ⚠️ Negative result | Improved recall slightly but reduced precision and F1 on development data. |
| Transformer NER | ⚠️ Partially complete | EXP-007 evaluated PubMedBERT epoch 3; broader training and tokenizer-alignment validation remain separate work. |
| Controlled harmonization | ✅ Complete | EXP-010: 6,338 occurrences; 651 mapped; 5,687 unmapped. |
| Domain-safe routing | ✅ Complete | 371 `drug_exposure`; 280 `condition_occurrence`; Observation-domain concepts not routed. |
| Mapping-quality evaluation | ✅ Complete | EXP-011: mapping precision 0.9662; vocabulary recall 0.9722. |
| Hybrid extraction | ✅ Complete | EXP-012 complete; EXP-013 exploratory; EXP-014A authoritative frozen evaluation; EXP-014B to EXP-014D complete. |
| Hybrid promotion decision | ❌ Not made | EXP-014B and EXP-014D completed. Production promotion needs evidence on downstream mapping, routing and review workload. |
| Dashboard | ✅ Implemented | `src/pipeline/build_dashboard.py`; generated HTML remains uncommitted. |
| Golden tests | ⚠️ Limited | 11 golden tests pass in a fresh virtual environment and in continuous integration; comprehensive end-to-end coverage remains limited. |
| Continuous integration | ✅ Implemented | `.github/workflows/ci.yml` runs the golden tests and the three audit scripts; first run passed on 2026-12-24. |
| Architecture decision records | ⚠️ Partial | Gate C/D decisions are recorded in the state register; standalone ADRs remain incomplete. |
| OMOP CDM validation | ❌ Not performed | Routing is domain-safe but does not establish OMOP CDM validity. |
| FHIR conformance validation | ❌ Not performed | Existing FHIR-shaped output is not conformance-tested. |
| End-to-end correctness evaluation | ❌ Not performed | No validated gold-to-correct-standardized-concept metric exists. |
| Public-release licensing audit | ⚠️ Partial | Code licensed under MIT (`LICENSE`). The BC5CDR corpus README carries a public domain notice. The externally supplied vocabulary is not distributed in the current tree. The mock terminology in the historical linking chain has no recorded source release. |
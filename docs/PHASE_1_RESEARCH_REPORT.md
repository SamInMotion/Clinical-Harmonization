# Phase 1 Research Report — Clinical Text Harmonization

**Date:** 2026-10-14  
**Status:** Phase 1 complete  
**Repository:** `clinical-harmonization`  
**Primary corpus:** BC5CDR  
**Project status:** Active research prototype; not a validated clinical system  

---

## 1. Research question

This project investigates:

> How reliably can biomedical text be transformed into standardized clinical concepts, and where do errors enter that transformation?

The original interview exercise asked for a pipeline that extracts clinical mentions, harmonizes them to standardized concepts, and reports the result. This project extends that task into a controlled research investigation:

- How do dictionary and transformer-based extractors differ?
- Can their complementary strengths be combined?
- Can confidence thresholding and span reconciliation improve the hybrid?
- Where do the remaining errors arise?
- Does improved extraction produce reliable standardized representations?

---

## 2. Scope

Phase 1 focuses on biomedical entity extraction, controlled-vocabulary mapping, domain-safe OMOP-style routing, abstention, and error analysis.

It deliberately does **not** claim end-to-end clinical correctness, OMOP CDM validity, FHIR conformance, semantic entity linking, LLM-based mapping, LOINC mapping, de-identification, or production deployment readiness.

The active harmonization vocabulary contains 29 concepts: 17 drugs, 11 conditions, and one observation concept. It is intentionally incomplete, allowing the project to distinguish extraction failure from vocabulary-driven abstention.

---

## 3. Methods

### Pipeline

```text
BC5CDR text
      |
      v
Dictionary or PubMedBERT extraction
      |
      v
Hybrid candidate construction
      |
      v
Controlled-vocabulary mapping
      |
      v
Domain-safe OMOP-style routing or abstention
      |
      v
Reporting and error analysis
```

### Extraction systems

| System | Description |
|---|---|
| Base dictionary | Exact normalized lookup built from BC5CDR training annotations |
| Word-boundary dictionary | Dictionary matching constrained by word boundaries |
| PubMedBERT | Biomedical transformer fine-tuned for BC5CDR NER |
| Dictionary-preferred hybrid | Retains dictionary predictions and adds non-overlapping high-confidence PubMedBERT predictions |
| Union-span reconciled hybrid | Merges overlapping same-type dictionary and PubMedBERT spans |

### Evaluation policy

Extraction was evaluated using:

- document-level character offsets;
- location-level gold spans;
- type-aware exact-span matching;
- identical evaluation logic across systems.

Earlier offset and matching errors were retained as provenance and corrected rather than silently discarded.

### Model-selection discipline

EXP-013 initially swept confidence thresholds on the BC5CDR test set. That result was reclassified as exploratory test-set model selection.

EXP-014A corrected the design:

1. Select the confidence threshold using the BC5CDR development set only.
2. Freeze the selected configuration.
3. Evaluate it once on the untouched test set.

EXP-014C applied the same principle to span-reconciliation strategies.

---

## 4. Extraction results

All results are on the BC5CDR test set.

| System | Precision | Recall | F1 |
|---|---:|---:|---:|
| Base dictionary, EXP-008 | 0.7981 | 0.5642 | 0.6611 |
| Word-boundary dictionary, EXP-009 | 0.8861 | 0.5641 | 0.6893 |
| PubMedBERT epoch 3, EXP-007 | 0.5475 | 0.7322 | 0.6265 |
| EXP-014A dictionary-preferred hybrid | 0.7609 | 0.7719 | 0.7664 |
| EXP-014C union-span reconciled hybrid (design followed test-set error analysis) | 0.7806 | 0.7904 | 0.7854 |

The dictionary extractor is more precise; PubMedBERT recovers more gold mentions. The hybrid combines these strengths: it substantially improves recall while retaining precision close to the dictionary baseline.

Abbreviation expansion was evaluated as a negative result: it increased recall slightly but reduced development F1 from 0.6812 to 0.6583.

---

## 5. Harmonization results

The EXP-010 dictionary-based pipeline processed 6,338 extracted occurrences.

| Measure | Result |
|---|---:|
| Mapped occurrences | 651 |
| Unmapped occurrences | 5,687 |
| Mapping rate over extracted occurrences | 10.3% |
| Routed to `drug_exposure` | 371 |
| Routed to `condition_occurrence` | 280 |
| Not routed | 5,687 |

The 10.3% figure is a mapping rate over extracted occurrences. It is not vocabulary coverage, extraction accuracy, mapping precision, or end-to-end correctness.

EXP-011 found:

| Measure | Result |
|---|---:|
| Mapped records | 651 |
| Gold-supported mappings | 629 |
| Mapping precision | 0.9662 |
| Vocabulary-representable gold entities | 647 |
| Vocabulary recall | 0.9722 |

A gold-supported mapping means that the mapped record matches a gold entity’s document-level span and type, and its mapped concept matches the normalized gold mention or a controlled variant. This does not establish semantic equivalence to an OMOP concept.

---

## 6. Error analysis

### EXP-014B: false positives of the dictionary-preferred hybrid

The dictionary-preferred hybrid produced 2,415 false positives, of which 994 were added by PubMedBERT.

Of those 994 transformer-added false positives:

| Error characteristic | Count | Share |
|---|---:|---:|
| Partial overlap with gold | 722 | 72.6% |
| Same-type partial overlap | 716 | 72.0% |
| Substring artifact | 720 | 72.4% |
| Fully disjoint from gold | 272 | 27.4% |
| Confidence at least 0.99 | 118 | 11.9% |

The dominant failure mode was therefore **same-type span-boundary disagreement**, not wholly invented entities.

### EXP-014C and EXP-014D: union-span hybrid

Union-span reconciliation reduced total false positives from 2,415 to 2,212 while improving precision, recall, and F1.

| Measure | EXP-014A | EXP-014C |
|---|---:|---:|
| False positives | 2,415 | 2,212 |
| Precision | 0.7609 | 0.7806 |
| Recall | 0.7719 | 0.7904 |
| F1 | 0.7664 | 0.7854 |

However, 355 of 374 reconciled-union false positives still partially overlapped gold, and 351 overlapped a same-type gold entity. Boundary disagreement remains the dominant error class.

---

## 7. Decision

**The EXP-014C union-span reconciled hybrid is the current best evaluated configuration, but it is not promoted to production.**

It improves both precision and recall relative to the dictionary-preferred hybrid, and it achieves the best test-set F1 of the evaluated configurations, 0.7854. Its design followed test-set error analysis (EXP-014B), so that figure is not an unbiased estimate; the development-selected frozen result is EXP-014A, F1 0.7664. However, its remaining errors are still predominantly boundary artifacts. These can propagate into incorrect normalized mentions, concept candidates, or routed records.

A production promotion decision would require evidence about how these errors affect downstream mapping, routing, review workload, and clinical-data quality.

---

## 8. What Phase 1 demonstrates

Phase 1 demonstrates that the project can:

- fine-tune and evaluate a biomedical transformer;
- compare deterministic and contextual extraction methods;
- construct and evaluate hybrid extraction strategies;
- separate exploratory model selection from final test evaluation;
- preserve negative results and evaluation corrections as provenance;
- distinguish extraction quality from mapping rate, mapping precision, and vocabulary recall;
- preserve unmapped mentions instead of forcing unsupported mappings;
- use error analysis to select the next intervention rather than optimize a single benchmark number.

---

## 9. Limitations

Phase 1 does not establish:

- clinical correctness;
- OMOP CDM validity;
- FHIR conformance;
- semantic correctness of lexical mappings;
- generalization beyond BC5CDR;
- production readiness;
- the value of embedding retrieval, reranking, or LLM-based mapping;
- the effect of contextual modifiers such as negation, temporality, or uncertainty.

The project also does not yet measure how many gold mentions become correct standardized OMOP or FHIR representations.

---

## 10. Phase 2 options

| Option | Research question | Why it is a natural next step |
|---|---|---|
| Embedding candidate retrieval and abstention | Does semantic retrieval improve accepted mapping correctness, or only candidate coverage? | Directly extends the central research question |
| OMOP NOTE_NLP representation | Can NLP output be represented in a provenance-aware OMOP structure? | Strengthens clinical-informatics depth |
| Forced-mapping ablation | What is the cost of forcing every mention into a mapping? | Tests the value of abstention |
| Domain-constraint ablation | How many incorrect mappings does domain filtering prevent? | Turns an existing design decision into a measured experiment |
| LOINC laboratory branch | Can structured laboratory names be mapped to LOINC with explicit candidate ranking? | Adds a distinct terminology use case |
| FHIR ↔ OMOP transformation | What changes between exchange-oriented and research-oriented representations? | Adds interoperability depth |
| Span-boundary modeling | Can the dominant hybrid error class be reduced directly? | Targets the strongest empirical finding from Phase 1 |

The recommended next phase is **embedding candidate retrieval with explicit abstention**, because it tests whether more semantically sophisticated retrieval improves accepted mapping correctness or merely increases candidate coverage.
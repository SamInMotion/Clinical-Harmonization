# EXP-010: controlled vocabulary coverage

**Date:** 2026-10-12  
**Status:** Completed  
**Baseline:** EXP-009 word-boundary dictionary pipeline  
**Input:** 500 raw BC5CDR test-set JSON abstracts  
**Vocabulary:** 29-concept OMOP exercise vocabulary  

## Objective

Increase useful vocabulary coverage while preserving domain-safe routing and
explicit abstention.

## Method

Added controlled normalization before exact vocabulary lookup:

- lowercase and whitespace normalization;
- curated spelling aliases;
- limited possessive normalization;
- limited plural normalization.

The aliases map British spellings to their supplied vocabulary equivalents:

- `hyperglycaemia` to `hyperglycemia`;
- `hypoglycaemia` to `hypoglycemia`.

The plural rule maps regular plural forms to their singular vocabulary forms.
It does not use fuzzy matching, embedding similarity, or automatic semantic
matching.

## Result

| Measure | EXP-009 baseline | EXP-010 controlled normalization |
|---|---:|---:|
| Extracted occurrences | 6,338 | 6,338 |
| Mapped | 540 | 651 |
| Unmapped | 5,798 | 5,687 |
| Vocabulary coverage | 8.5% | 10.3% |
| `drug_exposure` | 371 | 371 |
| `condition_occurrence` | 169 | 280 |

Controlled normalization added 111 mapped occurrences. All additional mappings
were routed to `condition_occurrence`.

## New mappings

| Mention | Concept | Occurrences |
|---|---|---:|
| `seizures` | Seizure | 103 |
| `Seizures` | Seizure | 5 |
| `tremors` | Tremor | 3 |

All new mappings are regular plural variants of existing Condition-domain
vocabulary concepts. No Observation-domain concept was routed to an OMOP
clinical table.

## Decision

Adopt controlled normalization in the EXP-010 harmonization pipeline.

Retain explicit abstention for mentions without an exact normalized, alias, or
controlled inflectional match. Do not enable automatic fuzzy matching.

## Comparison with submitted MVP

| Measure | Submitted MVP | EXP-010 |
|---|---:|---:|
| Extracted occurrences | 1,715 | 6,338 |
| Mapped | 579 | 651 |
| Unmapped | 1,136 | 5,687 |
| Vocabulary coverage | 33.8% | 10.3% |

EXP-010 maps more occurrences than the submitted MVP, but its coverage rate is
lower because its broader BC5CDR dictionary extractor produces many valid
biomedical mentions that are absent from the deliberately incomplete 29-concept
vocabulary.

## Claims boundary

This demonstrates improved vocabulary coverage through controlled
normalization. It does not establish independent mapping accuracy, end-to-end
OMOP correctness, clinical deployment readiness, or generalization beyond
BC5CDR.

## Mapping-quality evaluation

EXP-011 evaluated the 651 mapped records against location-level BC5CDR
test-set gold entities.

| Measure | Value |
|---|---:|
| Gold-supported mapped records | 629 |
| Unsupported mapped records | 22 |
| Mapping precision | 0.9662 |
| Vocabulary-representable gold entities | 647 |
| Vocabulary-representable mapped records | 629 |
| Vocabulary recall | 0.9722 |

Corrected 2026-12-23. An earlier version of this record said that the high
mapping precision confirmed the controlled plural variants. The measurement
supports a narrower statement. Controlled variants (plural, possessive and
spelling-alias rules, applied by exact lookup with no fuzzy matching) produced
111 of the 651 mapped records. Of these, 104 (93.7%) are gold-supported,
against 525 of 540 (97.2%) for exact-form matches. The unsupported records
fail on span or type. The pipeline maps 629 of 647 vocabulary-representable
gold entities.

## Accepted result

EXP-010 is accepted as an improvement over EXP-009:

- vocabulary coverage increased from 8.5% to 10.3%;
- mapped occurrences increased from 540 to 651;
- mapping precision is 0.9662;
- vocabulary recall is 0.9722.

The 22 unsupported mappings require separate error analysis and are not treated
as correct.
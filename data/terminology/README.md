# Terminology Files

This directory contains standardized clinical terminologies for entity linking.

## Files

### bc5cdr_dictionary.json
- Built from BC5CDR training set
- 2,328 unique entity forms (after filtering)
- Used for dictionary baseline NER

### snomed_ct_subset.json (to be created)
- SNOMED-CT concepts relevant to BC5CDR
- Format: concept_id, term, type (Chemical/Disease)

### icd10cm_subset.json (to be created)
- ICD-10-CM codes relevant to BC5CDR
- Format: code, description, type

### rxnorm_subset.json (to be created)
- RxNorm drug concepts relevant to BC5CDR
- Format: rxcui, name, type

## Data Sources

### SNOMED-CT
- Source: IHTSDO Snowstorm API or UMLS
- License: IHTSDO license (requires registration)
- URL: https://snowstorm.ihtsdotools.org/snowstorm/snomed-ct

### ICD-10-CM
- Source: CDC/NCHS
- License: Public domain
- URL: https://www.cdc.gov/nchs/icd/icd10cm.html

### RxNorm
- Source: NLM
- License: Public domain
- URL: https://www.nlm.nih.gov/research/umls/rxnorm/docs/rel.html

## Usage

Entity linking maps extracted entities (e.g., "hypertensive") to standardized concepts:
- SNOMED-CT: 38341003 (Hypertensive disorder)
- ICD-10-CM: I10 (Essential hypertension)

This enables interoperability across systems and research studies.

## Synthetic fixture

`synthetic_omop_exercise_vocabulary.json` is a synthetic 29-concept fixture with the same top-level schema as the externally supplied vocabulary. It contains 17 synthetic drug concepts, 11 synthetic condition concepts, and one synthetic observation concept.

It is intended only for schema-level and pipeline smoke testing. It does not reproduce EXP-010 harmonization results and must not be presented as equivalent to the externally supplied vocabulary.

## Redistribution status

- `bc5cdr_dictionary.json`, `bc5cdr_dictionary_abbreviation_aliases.json`, and `bc5cdr_dictionary_abbreviation_expanded.json` are derived from BC5CDR training annotations and may be redistributed.
- `omop_exercise_vocabulary.json` is externally supplied and is not redistributed. It is excluded through `.gitignore`.
- The synthetic fixture may be redistributed.

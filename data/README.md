# Data Directory

**Purpose:** Store raw and processed data for the clinical harmonization project.

---

## Directory Structure

Only this README and `data/terminology/` are tracked. `data/raw/` is local and untracked: it holds the BC5CDR files and the 500 raw JSON abstracts in `raw_json/` that `run_harmonization.py` reads. The SNOMED, ICD-10-CM, RxNorm and LOINC directories, `processed/` and `synthetic_fhir/` shown below are not part of the current pipeline and are not tracked.

data/
├── raw/
│ └── bc5cdr/
│ └── CDR_Data/
│ └── CDR.Corpus.v010516/
│ ├── CDR_TrainingSet.BioC.xml # 500 abstracts
│ ├── CDR_DevelopmentSet.BioC.xml # 500 abstracts
│ ├── CDR_TestSet.BioC.xml # 500 abstracts
│ ├── CDR_TrainingSet.PubTator.txt # Alternative format
│ ├── CDR_DevelopmentSet.PubTator.txt
│ └── CDR_TestSet.PubTator.txt
├── processed/
│ └── [processed datasets]
├── terminology/
│ ├── snomed/ # SNOMED-CT terminology
│ ├── icd10cm/ # ICD-10-CM codes
│ ├── rxnorm/ # RxNorm drug terminology
│ └── loinc/ # LOINC laboratory codes
└── synthetic_fhir/ # Synthetic FHIR resources

---

## BC5CDR Corpus

**Source:** Hugging Face (`bigbio/bc5cdr`)  
**License:** Public domain. The corpus README (`CDR_Data/README.txt`) carries a public domain notice stating that the National Library of Medicine and the U.S. Government have not placed any restriction on its use or reproduction, and asks that the authors be cited. The BigBio mirror also lists Public Domain Mark 1.0.  
**Citation:** Li et al. (2016), DOI: 10.1093/database/baw068

### Format

BioC XML format with:
- `<document>`: One PubMed abstract
- `<passage>`: Title or abstract text
- `<annotation>`: Entity mention with:
  - `type`: Chemical or Disease
  - `MESH`: MeSH identifier
  - `location offset` and `length`: Span in text
  - `text`: Entity mention

### Statistics

| Split | Abstracts | Annotations | Location records | Unique typed spans | Chemical | Disease |
|-------|-----------|-------------|------------------|--------------------|----------|---------|
| Training | 500 | 9,570 | 9,643 | 9,624 | 5,209 | 4,415 |
| Development | 500 | 9,773 | 9,816 | 9,797 | 5,354 | 4,443 |
| Test | 500 | 9,928 | 9,965 | 9,956 | 5,398 | 4,558 |

Counted from the BioC XML with `src/ner/load_bc5cdr.py` on 2026-12-23. Annotations are BioC annotation elements. Location records count every location of a discontinuous annotation. Unique typed spans remove duplicate location records (19 in training, 19 in development, 9 in test). The BC5CDR authors report 4,409 chemicals, 5,818 diseases and 3,116 chemical-disease relations for the whole corpus; those totals are not mention counts. Relations are not used by this project and were not counted here.

---

## Loading BC5CDR

### Using bioc library (recommended)

```python
from bioc import biocxml

# Load training set
with open("data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/CDR_TrainingSet.BioC.xml") as f:
    collection = biocxml.load(f)

# Iterate over documents
for doc in collection:
    print(f"Document ID: {doc.id}")
    for passage in doc.passages:
        print(f"  Passage type: {passage.infons['type']}")
        print(f"  Text: {passage.text[:100]}...")
        for ann in passage.annotations:
            print(f"    Entity: {ann.text} ({ann.infons['type']}) - MESH: {ann.infons.get('MESH', 'N/A')}")
```

### Manual XML parsing

```python
import xml.etree.ElementTree as ET

tree = ET.parse("data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/CDR_TrainingSet.BioC.xml")
root = tree.getroot()

for doc in root.findall('document'):
    doc_id = doc.find('id').text
    for passage in doc.findall('passage'):
        passage_type = passage.find('infon').text
        passage_text = passage.find('text').text
        for ann in passage.findall('annotation'):
            entity_type = ann.find('infon').text
            mesh_id = ann.find('infon[@key="MESH"]').text
            entity_text = ann.find('text').text
            print(f"{doc_id}: {entity_text} ({entity_type}) - MESH: {mesh_id}")
```

---

## Terminology Downloads

### SNOMED-CT

**Source:** IHTSDO Snowstorm or UMLS  
**License:** IHTSDO license (requires registration)  
**Note:** For this project, use a subset or UMLS-derived SNOMED-CT concepts

### ICD-10-CM

**Source:** CDC/NCHS  
**License:** Public domain  
**URL:** `https://www.cdc.gov/nchs/icd/icd10cm.html`

### RxNorm

**Source:** NLM  
**License:** Public domain  
**URL:** `https://www.nlm.nih.gov/research/umls/rxnorm/docs/rel.html`

### LOINC

**Source:** Regenstrief Institute  
**License:** LOINC license (requires agreement)  
**URL:** `https://loinc.org/use/loinc-tables`

---

## Data Provenance

See `MANIFEST.md` for the data source inventory. No separate terminology-version record is kept; the active vocabulary is a local 29-concept file described in `README.md`.

---

## Restricted Data

**Important:** No restricted clinical data (e.g., n2c2, MIMIC-III) will be committed to this repository. If such data is used locally under DUA, it must remain in a separate, non-committed directory and never appear in public outputs.

---

**Last updated:** 2026-12-23

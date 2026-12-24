#!/usr/bin/env bash
set -euo pipefail

# Reproduce the core Clinical Harmonization results.
#
# Requirements:
# - BC5CDR BioC XML files must be available at:
#   data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/
# - The trained PubMedBERT epoch-3 checkpoint must be available at:
#   output/training/pubmedbert_bc5cdr/epoch_3/
# - The 500 raw BC5CDR JSON abstracts must be available at:
#   data/raw/raw_json/
# - The externally supplied vocabulary must be available locally at:
#   data/terminology/omop_exercise_vocabulary.json
#
# This script does not download restricted or externally supplied data.

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

PYTHON="${PYTHON:-.venv/Scripts/python.exe}"

if [[ ! -x "$PYTHON" ]]; then
  echo "Project interpreter not found: $PYTHON"
  echo "Create and activate the virtual environment first, or set PYTHON."
  exit 1
fi

REQUIRED_PATHS=(
  "data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/CDR_TrainingSet.BioC.xml"
  "data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/CDR_DevelopmentSet.BioC.xml"
  "data/raw/bc5cdr/CDR_Data/CDR.Corpus.v010516/CDR_TestSet.BioC.xml"
  "data/terminology/bc5cdr_dictionary.json"
  "data/terminology/omop_exercise_vocabulary.json"
  "data/raw/raw_json"
  "output/training/pubmedbert_bc5cdr/epoch_3"
)

for required_path in "${REQUIRED_PATHS[@]}"; do
  if [[ ! -e "$required_path" ]]; then
    echo "Missing required input: $required_path"
    echo "This repository does not redistribute the BC5CDR corpus, trained checkpoint, or externally supplied vocabulary."
    exit 1
  fi
done

echo "=== 1. EXP-010 harmonization pipeline ==="
"$PYTHON" src/pipeline/run_harmonization.py \
  --input-dir data/raw/raw_json \
  --dictionary data/terminology/bc5cdr_dictionary.json \
  --vocabulary data/terminology/omop_exercise_vocabulary.json \
  --output-dir output/harmonization/exp010

echo "=== 2. EXP-008 base-dictionary evaluation ==="
"$PYTHON" src/ner/evaluate_dictionary_exp008.py

echo "=== 3. EXP-011 mapping-quality evaluation ==="
"$PYTHON" src/evaluation/evaluate_mapping_quality.py

echo "=== 4. EXP-012 test-set prediction export ==="
"$PYTHON" src/evaluation/export_exp012_predictions.py

echo "=== 5. EXP-012 unthresholded hybrid evaluation ==="
"$PYTHON" src/evaluation/evaluate_hybrid_extraction.py

echo "=== 6. EXP-013 exploratory test-set threshold sweep ==="
"$PYTHON" src/evaluation/evaluate_hybrid_confidence.py

echo "=== 7. EXP-014A development prediction export ==="
"$PYTHON" src/evaluation/export_exp014a_development_predictions.py

echo "=== 8. EXP-014A development threshold selection ==="
"$PYTHON" src/evaluation/evaluate_exp014a_development_threshold_sweep.py

echo "=== 9. EXP-014A frozen test evaluation ==="
"$PYTHON" src/evaluation/evaluate_exp014a_frozen_test_hybrid.py

echo "=== 10. EXP-014B dictionary-preferred hybrid error analysis ==="
"$PYTHON" src/evaluation/analyze_exp014b_hybrid_false_positives.py

echo "=== 11. EXP-014C development span-reconciliation sweep ==="
"$PYTHON" src/evaluation/evaluate_exp014c_development_span_reconciliation.py

echo "=== 12. EXP-014C frozen union-span test evaluation ==="
"$PYTHON" src/evaluation/evaluate_exp014c_frozen_test_span_reconciliation.py

echo "=== 13. EXP-014D union-span error analysis ==="
"$PYTHON" src/evaluation/analyze_exp014d_union_span_false_positives.py

echo "=== 14. Dashboard ==="
"$PYTHON" src/pipeline/build_dashboard.py

echo ""
echo "Core reproduction complete."
echo "Key outputs:"
echo "- output/evaluation/exp014a_frozen_test_evaluation.json"
echo "- output/evaluation/exp014c_frozen_test_span_reconciliation.json"
echo "- output/evaluation/exp014d_union_span_false_positive_analysis.json"
echo "- output/dashboard/clinical_harmonization_dashboard.html"
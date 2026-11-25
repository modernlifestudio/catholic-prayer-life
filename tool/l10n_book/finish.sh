#!/bin/bash
# usage: finish.sh "Chapter name"
set -e
cd /workspace/l10n-1.2.0/book
python3 check.py | head -2
python3 log_gen.py
cp batch_*.py check.py log_gen.py dump.py exclude.py finish.sh excluded.json report.json /workspace/prayer-life-1.0.2/src/tool/l10n_book/
cp /workspace/aso/localisation-review-log.md /workspace/prayer-life-1.0.2/src/docs/localisation-review-log.md 2>/dev/null || true
cd /workspace/prayer-life-1.0.2/src
export PATH=/home/box/sdk/flutter/bin:$PATH
flutter analyze 2>&1 | tail -1
flutter test > /tmp/finish_test.txt 2>&1 || { tail -5 /tmp/finish_test.txt; echo 'TESTS FAILED - not committing'; exit 1; }
tail -1 /tmp/finish_test.txt
git add -A
git commit -qm "Machine-translate $1 (es/fr/pt/it, checked, logged as machine, reviewed: no)"
git log --oneline | head -1

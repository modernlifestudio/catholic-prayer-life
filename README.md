# Catholic Prayer Life

The original app, with the manuscript library and the requested update folded in. Bundle `com.modernlife.catholicPrayer`. Display name Catholic Prayer Life. Team `S9T6GF59C6`. Pubspec version `1.0.1+6`.

This tree does not sign or upload a release.

```bash
flutter analyze
flutter test
```

The manuscript audit is `audit/library-audit.md`. Regenerating it needs `pdftotext` and the PDF in `audit/inputs/`:

```bash
python3 tool/reconcile_library.py
python3 tool/reconcile_library.py --check
```

The running app loads `assets/data/book_prayers.json` into the existing library model. Human collation of the full manuscript is still outstanding.

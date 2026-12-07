# Quest: prolog-llm

> Build a language model whose knowledge and inference live in Prolog.

Started 2026-12-07 23:51. This quest has no end: each cycle pushes it forward.

## Cycle 1 · 2026-12-07 23:51 (14m28s)

**Failed:** chat: read stream: context canceled

## Cycle 2 · 2026-12-08 00:06 (13m0s)

**Done:** Wired up the full cycle-1 pipeline: ran `build_ngrams.py` to produce `data/ngrams.pl` (10 sentences, 100 tokens, 89 bigrams), fixed four real bugs in `src/lm.pl` (broken increment helper, unreachable sampling fallback, placeholder/incorrect perplexity math, dead `vocabulary_size/1`), and recorded everything in `docs/findings.md` plus a new README; committed to `quest/prolog-llm`.

**Result:** Python tooling verified end-to-end (`python3 src/build_ngrams.py` runs clean); the Prolog code is hand-reviewed but unexecuted since no `swipl`/`gprolog` exists on this machine — noted as an open risk in findings.

**Next:** Install SWI-Prolog and smoke-test `lm.pl` (load facts, run `generate/2`, check perplexity), then add add-k smoothing/back-off and a Python reference model to diff numbers.

Progress: yes (1.00) · files: data/corpus.txt, src/build_ngrams.py, src/lm.pl · 12 model calls · 54531 prompt tokens (50551 cached) · 3949 generated

_Cycle 3 interrupted after 5m1s; it will run again._

## Cycle 3 · 2026-12-08 00:27 (11m40s)

**Failed:** stopped after 12 model calls without a final answer

## Cycle 4 · 2026-12-08 00:38 (6m30s)

**Failed:** stopped after 12 model calls without a final answer

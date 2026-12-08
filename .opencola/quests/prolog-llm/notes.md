prolog-llm: language model with knowledge and inference in Prolog. ISO-only (SWI/GNU), Python for tooling/data-prep.

DONE cycle 1: `build_ngrams.py` tokenizes `data/corpus.txt` (10 sentences, 100 tokens) into `ngram(W1,W2,Next,Count)` facts → `data/ngrams.pl` (89 bigrams). Fixed four bugs in `src/lm.pl`: broken increment helper, unreachable sampling fallback, wrong perplexity math, dead `vocabulary_size/1`. README + `docs/findings.md` committed to `quest/prolog-llm`.

DONE latest cycle: SWI-Prolog 11 installed. Smoke tests via `swipl -q -g "consult(...)"`. Both fail: `generate(10, Ws)` exits with failure; `perplexity/2` errors out. Traced `generate/2` failure to broken `list_to_set_/2` (infinite recursion on duplicates) poisoning `random_word/1`, and confirmed clause-order hazard in `generate_loop`. Isolated via targeted success/failure probes. Root cause pinned down, fix not yet applied.

WORKS: Python pipeline runs clean end-to-end. Prolog loads but does not execute correctly.
DOES NOT WORK: `generate/2` and `perplexity/2` both broken at runtime. `weighted_next('<s>','a',_)` fails; `generate_loop` fails; vocabulary dedup is the root cause.

OPEN THREADS:
1. Replace `list_to_set_/2` with `sort/2`, re-test `generate(10,Ws)`, then fix and print baseline perplexity into docs/findings.md.
2. Add add-k smoothing and back-off to handle unseen bigrams.
3. Write a Python reference model (unigram/bigram) to diff numbers against Prolog — validates both sides.

NEXT IDEAS: longer

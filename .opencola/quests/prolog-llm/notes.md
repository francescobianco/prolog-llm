prolog-llm: language model with knowledge and inference in Prolog. ISO-only (SWI/GNU), Python for tooling/data-prep.

DONE cycle 1: `build_ngrams.py` tokenizes `data/corpus.txt` (10 sentences, 100 tokens) into `ngram(W1,W2,Next,Count)` facts → `data/ngrams.pl` (89 bigrams). Fixed four bugs in `src/lm.pl`: broken increment helper, unreachable sampling fallback, wrong perplexity math, dead `vocabulary_size/1`. README + `docs/findings.md` committed to `quest/prolog-llm`.

DONE latest cycle: SWI-Prolog 11 installed. Smoke tests run via `swipl -q -g "consult(...)"`. Both fail: `generate(10, Ws)` exits with failure; `perplexity/2` errors out. Real bugs confirmed — likely in `generate_loop/4`, `weighted_next/3`, or `log_prob/4` fallback (probably the `I >= N` cut clause or `length(Words,N)` unification order). Exact fault not yet isolated; trace run was cut off.

WORKS: Python pipeline runs clean end-to-end. Prolog now loads but does not execute correctly.
DOES NOT WORK: `generate/2` and `perplexity/2` both broken at runtime.

OPEN THREADS:
1. Debug `generate/2` step-by-step under trace; fix first real bug found, then get perplexity printing a number and record baseline PPL in docs/findings.md.
2. Add add-k smoothing and back-off to handle unseen bigrams.
3. Write a Python reference model (unigram/bigram) to diff numbers against Prolog — validates both sides.

NEXT IDEAS: longer contexts (trigrams), tokenizer improvements, learned representations as rules/weights (embeddings,

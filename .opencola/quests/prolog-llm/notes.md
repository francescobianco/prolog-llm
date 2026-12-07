prolog-llm: language model with knowledge and inference in Prolog. ISO-only (SWI/GNU), no interpreter on this machine yet — Python for tooling/data-prep, hand-review for Prolog correctness.

DONE cycle 1: `build_ngrams.py` tokenizes `data/corpus.txt` (10 sentences, 100 tokens) into `ngram(W1,W2,Next,Count)` facts → `data/ngrams.pl` (89 bigrams). Fixed four bugs in `src/lm.pl`: broken increment helper, unreachable sampling fallback, wrong perplexity math, dead `vocabulary_size/1`. README + `docs/findings.md` committed to `quest/prolog-llm`.

WORKS: Python pipeline runs clean end-to-end.
DOES NOT WORK / UNVERIFIED: Prolog code never executed — no `swipl`/`gprolog` installed. This is the top open risk; all Prolog correctness claims are hand-reviewed only.

OPEN THREADS:
1. Install SWI-Prolog, smoke-test `lm.pl`: load facts, run `generate/2`, check perplexity output.
2. Add add-k smoothing and back-off to handle unseen bigrams.
3. Write a Python reference model (unigram/bigram) to diff numbers against Prolog — validates both sides.

NEXT IDEAS: longer contexts (trigrams), tokenizer improvements, learned representations as rules/weights (embeddings, attention-like lookups). Keep evaluation (perplexity/held-out accuracy) and log how each change moves it.

OPERATOR WISHES: get SWI-Prolog installed ASAP so we can stop hand-waving Prolog correctness.

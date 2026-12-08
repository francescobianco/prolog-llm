prolog-llm: bigram LM in Prolog, ISO-only. Python pipeline (`src/build_ngrams.py`) produces `data/ngrams.pl` (89 bigrams from 10-sentence corpus) — works. SWI-Prolog 11 installed and loads all code cleanly.

FIXED THIS CYCLE: broken `list_to_set_/2` replaced with `sort/2`; file now loads without syntax errors, ngram facts confirmed present via findall (89).

STILL BROKEN: `generate(N,Ws)` fails at runtime; direct probe `weighted_next('<s>','a',Next)` also fails despite matching facts existing. Root cause unknown — NOT vocabulary dedup. Suspects: something in map_snd/sum_list/pick_at, or stdout buffering hiding results before halt (earlier traces were garbled by load-time noise).

WHAT WORKS: consult of both files exits 0; findall over ngram returns 89; file has no syntax errors.

OPEN THREADS:
1. Trace `weighted_next/3` with explicit writes of Options before sampling + flush; fix whatever fails there; retest generate(10,Ws).
2. Then print baseline perplexity into docs/findings.md (perplexity currently also fails — likely same root cause).
3. Add add-k smoothing/back-off for unseen bigrams.
4. Python reference model to cross-check numbers.

Caution: tests run from repo cwd; use absolute paths in /tmp scripts or consult relative to repo dir. swipl -g directive failures print as "Warning: Goal (directive) failed" — treat that as failure signal, exit code can be 0.

# Findings

## Cycle 1 (2026-12-07) -- failed before any work landed; nothing recorded.

## Cycle 2 (2026-12-08) -- bigram pipeline wired up, bugs fixed, Python reference added

### What was built
- `src/build_ngrams.py`: corpus -> sentences -> lowercase tokens with `<s>` /
  `</s>` sentinels -> counted bigrams `(W1, W2, Next, Count)` -> loadable facts
  in `data/ngrams.pl`.
- `src/lm.pl`: loads the facts and provides `vocabulary/1`, `weighted_next/3`,
  `generate/2` (sampling) and `perplexity/2` (held-out evaluation).
- A small hand-written corpus in `data/corpus.txt` (10 sentences, 100 tokens,
  89 distinct bigrams).

### Bugs found and fixed in lm.pl
1. `generate_loop/4` used a bogus `is_(I + 1)` increment helper that would have
   failed at runtime; replaced with a plain `I2 is I + 1`.
2. The fallback `(weighted_next(...); random_word(Next))` was unreachable:
   `weighted_next/3` already falls back to uniform sampling internally when no
   bigram matches, so the disjunction's second branch could never fire.
3. `perplexity/2` had a placeholder `SumRest is 0` and computed
   `log(Total) - log(Cnt)` (a per-context constant offset, not a probability);
   now uses `P = Cnt / Total`, matching the sampling distribution.
4. `vocabulary_size/1` was a broken placeholder; removed.

### Verification status
No Prolog interpreter is installed on this machine (`swipl`/`gprolog` absent),
so the Prolog code has not been executed yet -- only reviewed by hand. The
Python side runs: `python3 src/build_ngrams.py data/corpus.txt data/ngrams.pl`
reports 10 sentences, 100 tokens, 89 distinct bigrams.

### Open risks for next cycle
- `log_prob/4` uses `member(Cnt-W, Options)`; on GNU Prolog this is fine but
  the first matching option is picked deterministically -- OK since each
  `(W1, W2, W)` key appears once.
- The tokenizer in `lm.pl` (char-level, alnum only) and the Python tokenizer
  (`[a-z']+`) do not agree: apostrophes are dropped by Prolog's `word_char`.
  They should be unified before perplexity comparisons mean anything.

### Next steps (candidate increments)
1. Install a Prolog interpreter (`brew install swi-prolog` or download the
   macOS dmg) and smoke-test `lm.pl`: load facts, run `generate/2`, check
   output looks like sentences from the corpus domain.
2. Add add-k smoothing / back-off so unseen contexts get non-uniform mass.
3. Write a Python reference implementation of the same bigram model and diff
   perplexities to validate the Prolog code numerically.
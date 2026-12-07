# Quest: prolog-llm

Build a language model whose knowledge and inference live in Prolog.

This is an endless quest: it is never finished, only pushed forward. Each
cycle adds one concrete, working increment.

## Direction

1. Language modelling as facts and rules: a corpus turned into n-gram facts
   (`ngram(W1, W2, Next, Count)`), and sampling as predicates.
2. Grow from there: smoothing and back-off, a tokenizer written in Prolog,
   longer contexts, then learned representations expressed as rules and
   weights (embeddings, attention-like lookups).
3. Keep a small evaluation (perplexity or held-out accuracy) and record how
   each change moves it.

## Constraints

- Standard ISO Prolog, so the code runs on SWI-Prolog and GNU Prolog.
- SWI-Prolog 11 is installed: `swipl` (also at ~/bin/swipl). Run and test
  every Prolog file you write, for example
  `swipl -q -g "main" -t halt src/lm.pl`, and keep small tests in `tests/`.
  Use python3 for tooling and data preparation.
- Keep the repository tidy: code in `src/`, data in `data/`, findings in
  `docs/`, and a README explaining how to run things.

## How to steer

Edit this file and push it to `main` or to `quest/prolog-llm`, or attach to the
running quest: `opencola quest attach prolog-llm`.

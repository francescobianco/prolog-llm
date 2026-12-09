Quest: prolog-llm — Prolog-based language model (ngram → smoothing → embeddings).

State: src/lm.pl has working ngram loading (89 facts), vocabulary (64 words), weighted sampling, and generation from vocabulary alone. char_lowercase/2 was rewritten to handle SWI integer codes (0'P style) and GNU Prolog atoms portably via atom/char_code branching — no more type-errors on lowercase conversion.

What works: ngram fact loading, vocabulary extraction, weighted random sampling produces valid words from the known vocabulary set.

What does not: tokenize_words still fails silently on string input despite char_lowercase fix. The failure is downstream of case conversion — likely in split_lower recursion or string-to-char-list conversion. Perplexity evaluation remains fully blocked because tokenization never completes. No held-out corpus scoring possible yet.

Key decisions: portable character handling across SWI/GNU Prolog using integer codes with atom fallback; keep code modular (tokenizer, ngram store, sampler, evaluator as separate predicates).

Open threads: debug tokenize_words path — test intermediate steps with minimal queries like split_lower([0'P,0'r], L) to isolate string conversion vs word splitting logic. Handle edge cases: unicode chars, punctuation stripping, empty tokens. Add GNU Prolog compatibility tests once core pipeline works on SWI.

Next ideas: once tokenization works, implement held-out perplexity scoring (log-probability of test ngrams). Then add Kne

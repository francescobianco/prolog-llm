# prolog-llm

A language model whose knowledge and inference live in Prolog: a corpus is
turned into n-gram facts, and sampling / evaluation are ordinary Prolog
predicates. Standard ISO Prolog; targets SWI-Prolog and GNU Prolog.

## Layout

- `src/lm.pl` -- the model: vocabulary, weighted sampling, generation, perplexity.
- `src/build_ngrams.py` -- corpus -> bigram facts (`data/ngrams.pl`).
- `data/corpus.txt` -- small training corpus (10 sentences on logic programming).
- `docs/findings.md` -- per-cycle findings and bug log.

## Usage

Build the facts (Python 3, no dependencies):

    python3 src/build_ngrams.py data/corpus.txt data/ngrams.pl

Run the model in Prolog (SWI-Prolog shown; GNU Prolog similar):

    swipl -q -s src/lm.pl
    ?- consult('data/ngrams.pl').
    ?- generate(10, Words), write_words(Words).   % sample 10 words
    ?- perplexity("Prolog is a logic programming language.", PPL).

## Status

Early. The pipeline exists but no Prolog interpreter is installed on this
machine yet, so the Prolog code is reviewed by hand only; see
`docs/findings.md` for details and next steps.
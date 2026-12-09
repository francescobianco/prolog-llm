:- consult("src/lm.pl").

smoke :-
    % fact base loaded standalone by lm.pl itself
    findall(ngram(_, _, _, _), ngram(_, _, _, _), Facts),
    assert_fact_count(Facts, N),
    (   N > 0 -> true ; halt(1) ),
    format("ngrams: ~d~n", [N]),

    % vocabulary is non-trivial
    vocabulary(Vocab), length(Vocab, VN),
    (   VN > 10 -> true ; halt(1) ),
    format("vocab: ~d words~n", [VN]),

    % sampling works and yields known words
    generate(10, Words),
    maplist(member_chk(Vocab), Words),
    format("sample: ~w~n", [Words]),

    % perplexity is a positive float
    perplexity("prolog is a logic programming language", PPL),
    (   number(PPL), PPL > 0 -> true ; halt(1) ),
    format("perplexity: ~2f~n", [PPL]),
    format("SMOKE OK~n").

assert_fact_count(Facts, N) :- length(Facts, N).
member_chk(Vocab, W) :- member(W, Vocab).

:- smoke.
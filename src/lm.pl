% Load the ngram facts built by src/build_ngrams.py.
:- consult('data/ngrams.pl').

% map_snd(Pairs, Values): extract the value of each Key-Value pair.
map_snd([], []).
map_snd([(_, V) | Rest], [V | Vs]) :-
    map_snd(Rest, Vs).

list_to_set_(L, Out) :- sort(L, Out).

% --- portable randomness ----------------------------------------------------

% rand_float(F): uniform in [0,1). Uses random/1 on SWI-Prolog; a portable
% LCG elsewhere (GNU Prolog has no built-in random/1). Clause order matters:
% the native random/1 is tried first so GNU Prolog's lack of it falls through
% to the LCG. (Note: `current_prolog_flag(swi,_)` fails on SWI 11 because the
% flag is not defined by default, so it cannot gate this reliably.)
rand_float(F) :- random(Float), F = Float.
rand_float(F) :- rand_float_lcg(F).

% LCG fallback with state in the dynamic database (seeded on first use).
:- dynamic lcg_state/1.

rand_float_lcg(F) :-
    (   lcg_state(S)
    ->  true
    ;   assertz(lcg_state(42)), S = 42
    ),
    retract(lcg_state(S)),
    % Knuth's LCG constants; mod 2^61-1 keeps integers well below the
    % bignum limit on GNU Prolog.
    M is 2305843009213693951,
    S2 is (159746053 * S + 49979) mod M,
    assertz(lcg_state(S2)),
    F is S2 / M.

rand_int(N, R) :- N > 0, rand_float(F), R is floor(F * N).

% --- vocabulary ------------------------------------------------------------

vocabulary(Vocab) :-
    findall(W2, ngram(_, _, W2, _), AllW2),
    list_to_set_(AllW2, Vocab).

random_word(W) :-
    vocabulary(Vocab),
    length(Vocab, N),
    rand_int(N, I),
    nth1(I, Vocab, W).

% --- sampling -------------------------------------------------------------

weighted_next(W1, W2, Next) :-
    findall(Next-C, ngram(W1, W2, Next, C), Options),
    (   Options \= []
    ->  map_snd(Options, Counts), sum_list(Counts, Total),
        rand_int(Total, R0),
        % Clamp: floating-point rounding can make R == Total; pick_at then
        % exhausts all clauses. Max(R0, Total-1) keeps it in range.
        R is max(R0, Total - 1),
        (   R < Total -> true ; R =:= Total - 1 ),
        pick_at(R, 0, Options, Next)
    ;   random_word(Next)
    ).

% pick_at(R, Acc, Pairs, W): first pair where R < cumulative count.
pick_at(_, _, [], _) :- fail. % unreachable when total > 0
pick_at(R, Acc, [(W, C) | _], W) :- R < Acc + C, !.
pick_at(R, Acc, [(_, C) | Rest], Next) :-
    Acc2 is Acc + C,
    pick_at(R, Acc2, Rest, Next).

% --- generation -----------------------------------------------------------

generate(N, Words) :-
    % Seed the context with a concrete second token sampled from words that
    % follow '<s>' in the corpus. This avoids the unbound-W2 failure where
    % weighted_next('<s>', _Var, Next) has no matching ngram facts.
    findall(W2, ngram('<s>', W2, _, _), Followers),
    (   Followers \= []
    ->  length(Followers, Len), rand_int(Len, I), nth1(I, Followers, W2)
    ;   random_word(W2)
    ),
    generate_loop(['<s>', W2], 0, N, [], Words).

% Base case: stop when I >= N (the list pattern is irrelevant here).
generate_loop(_, I, N, Acc, Out) :- I >= N, !, reverse(Acc, Out).
generate_loop([W1, W2 | Rest], I, N, Acc, Out) :-
    % Guard: context must be bound atoms before sampling/printing.
    atom(W1), atom(W2),
    weighted_next(W1, W2, Next),
    atom(Next),
    I2 is I + 1,
    generate_loop([W2, Next | Rest], I2, N, [Next | Acc], Out).

% Traced variant: prints each step after Next is bound.
generate_loop_dbg([W1, W2 | Rest], I, N, Acc, Out) :-
    format("  step ~d: ctx=(~w, ~w) -> ", [I, W1, W2]),
    weighted_next(W1, W2, Next),
    atom(Next),
    format("~w~n", [Next]),
    I2 is I + 1,
    generate_loop_dbg([W2, Next | Rest], I2, N, [Next | Acc], Out).
generate_loop_dbg(_, I, N, Acc, Out) :- I >= N, !, reverse(Acc, Out).

generate_debug(N, Words) :-
    format("generate_debug: ~d words~n", [N]),
    findall(W2, ngram('<s>', W2, _, _), Followers),
    (   Followers \= []
    ->  length(Followers, Len), rand_int(Len, I), nth1(I, Followers, W2)
    ;   random_word(W2)
    ),
    generate_loop_dbg(['<s>', W2], 0, N, [], Words).

% --- evaluation -----------------------------------------------------------

perplexity(Text, PPL) :-
    tokenize_words(Text, Tokens),
    length(Tokens, N),
    N > 0,
    vocabulary(Vocab),
    length(Vocab, V),
    log_prob(Tokens, ['<s>' | Tokens], SumLogP, V),
    PPL is -SumLogP / N.

log_prob([], _, 0, _).
log_prob([W | Ws], [Prev1, Prev2 | CtxRest], Sum, V) :-
    (   findall(W-Cnt, ngram(Prev1, Prev2, W, Cnt), Options),
        Options \= []
    ->  map_snd(Options, Counts), sum_list(Counts, Total),
        member(W-Cnt, Options),
        P is Cnt / Total
    ;   P = 1.0 / V
    ),
    log(P, LogP),
    Sum2 is Sum + LogP,
    log_prob(Ws, [Prev2, W | CtxRest], Sum2, V).

% --- tokenization ---------------------------------------------------------

tokenize_words(Text, Words) :-
    string_chars(Text, Chars),
    split_lower(Chars, LowerChars),
    split_words(LowerChars, Words).

split_lower([], []).
split_lower([C | Cs], [L | Rest]) :- char_lowercase(C, L), split_lower(Cs, Rest).

% char_lowercase(Char, Lower): maps a character to its lowercase.
char_lowercase(Code, Lower) :-
    (   atom(Code) -> char_code(Code, C) ; Code = C ),
    (   C >= 0'A, C =< 0'Z -> Lower is C + 32 ; Lower = C ).

split_words([], []).
split_words([C | Cs], Words) :-
    (   word_char(C)
    ->  take_while(word_char, [C | Cs], Word, Rest),
        split_words(Rest, WordsRest),
        append([Word], WordsRest, Words)
    ;   split_words(Cs, Words)
    ).

word_char(C) :- char_type(C, alnum).

take_while(_, [], [], []) :- !.
take_while(Pred, [C | Cs], [C | Rest], Out) :-
    call(Pred, C),
    take_while(Pred, Cs, Rest, Out).
take_while(_, Cs, [], Cs).

% --- entry point ----------------------------------------------------------

main :-
    findall(_, ngram(_, _, _, _), Ns), length(Ns, N),
    format("Loading ~d ngram facts~n", [N]),
    vocabulary(Vocab), length(Vocab, VocabSize),
    format("Vocabulary: ~d words~n", [VocabSize]),
    nl,
    format("--- Generation (10 words) ---~n"),
    generate_debug(10, Words),
    print_words(Words), nl,
    nl,
    format("--- Tokenization test ---~n"),
    Text = "Prolog is a logic programming language.",
    tokenize_words(Text, Tokens),
    format("Tokens: ~w~n", [Tokens]),
    nl,
    format("--- Perplexity test ---~n"),
    perplexity(Text, PPL),
    format("Perplexity of \"~s\": ~4f~n", [Text, PPL]).

print_words([]).
print_words([W | Ws]) :- print(W), (Ws = [] -> nl ; write(' '), print_words(Ws)).
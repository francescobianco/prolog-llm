% lm.pl -- a bigram language model in Prolog.
%
% Load with:  swipl -q -s src/lm.pl   (or: gprolog --consult-file src/lm.pl)
% Then run:   ?- generate(10, Words).
%            ?- perplexity("Prolog is a logic programming language.", PPL).

:- dynamic ngram/4.

% Load the fact base ourselves so lm.pl works standalone (no external consult).
% Try a few relative paths so it also works when loaded from a subdirectory;
% warn and continue if the file is missing.
:- (   catch(consult("data/ngrams.pl"), _, true)
   ;   catch(consult("../data/ngrams.pl"), _, true)
   ).

% --- helpers --------------------------------------------------------------

sum_list([], 0).
sum_list([X | Xs], S) :- sum_list(Xs, S2), S is X + S2.

% map_snd(Goal, Pairs, Values): map each Key-Value pair to its value via Goal.
map_snd(_, [], []).
map_snd(Goal, [Pair | Rest], [V | Vs]) :-
    Pair = (_, V),
    call(Goal, V),
    map_snd(Goal, Rest, Vs).

list_to_set_(L, Out) :- sort(L, Out).

% rand_int(N, R): uniform integer in [0, N-1]. SWI has random/1 (float);
% scale it down. (GNU Prolog would need its own PRNG here.)
rand_int(N, R) :- N > 0, random(Float), R is floor(Float * N).

% --- vocabulary ------------------------------------------------------------

vocabulary(Vocab) :-
    findall(W2, ngram(_, _, W2, _), AllW2),
    list_to_set_(AllW2, Vocab).

% --- sampling -------------------------------------------------------------

random_word(W) :-
    vocabulary(Vocab),
    length(Vocab, N),
    rand_int(N, I),
    nth1(I, Vocab, W).

% weighted_next(W1, W2, Next): sample Next with probability proportional to
% the counts of ngram(W1, W2, Next, _); fall back to uniform vocabulary.
weighted_next(W1, W2, Next) :-
    findall(Next-C, ngram(W1, W2, Next, C), Options),
    (   Options \= []
    ->  map_snd(succeed, Options, Counts), sum_list(Counts, Total),
        rand_int(Total, R), pick_at(R, 0, Options, Next)
    ;   random_word(Next)
    ).

pick_at(_, _, [], _) :- fail. % unreachable when total > 0
pick_at(R, Acc, [(W, C) | _], W) :- R < Acc + C, !.
pick_at(R, Acc, [(_, C) | Rest], Next) :-
    Acc2 is Acc + C,
    pick_at(R, Acc2, Rest, Next).

% --- generation -----------------------------------------------------------

% generate(N, Words): sample N words starting from the <s> sentinel.
generate(N, Words) :-
    length(Words, N),
    generate_loop(['<s>' | _], 0, N, Words).

generate_loop([_, _ | _], I, N, _) :- I >= N, !.
generate_loop([W1, W2 | Rest], I, N, [Next | Out]) :-
    weighted_next(W1, W2, Next),
    I2 is I + 1,
    generate_loop([W2, Next | Rest], I2, N, Out).

% --- evaluation -----------------------------------------------------------

% perplexity(Text, PPL): mean per-token inverse probability under the model.
% Unknown bigram contexts get probability 1/V (uniform fallback).
perplexity(Text, PPL) :-
    tokenize_words(Text, Tokens),
    length(Tokens, N),
    N > 0,
    vocabulary(Vocab),
    length(Vocab, V),
    log_prob(Tokens, ['<s>' | Tokens], SumLogP, V),
    PPL is -SumLogP / N.

% log_prob(Words, Context, Sum, V): sum of log probabilities of each word
% given its bigram context (Prev1, Prev2).
log_prob([], _, 0, _).
log_prob([W | Ws], [Prev1, Prev2 | CtxRest], Sum, V) :-
    (   findall(W-Cnt, ngram(Prev1, Prev2, W, Cnt), Options),
        Options \= []
    ->  map_snd(succeed, Options, Counts), sum_list(Counts, Total),
        member(Cnt-W, Options),
        P is Cnt / Total
    ;   P = 1.0 / V
    ),
    log(P, LogP),
    Sum2 is Sum + LogP,
    log_prob(Ws, [Prev2, W | CtxRest], Sum2, V).

% --- tokenization ---------------------------------------------------------

tokenize_words(Text, Words) :-
    split_lower(Text, LowerChars),
    split_words(LowerChars, Words).

split_lower([], []).
split_lower([C | Cs], [L | Rest]) :- char_lowercase(C, L), split_lower(Cs, Rest).

char_lowercase(C, L) :- (C >= 0'A, C =< 0'Z -> L is C + 32; L = C).

split_words([], []).
split_words([C | Cs], Words) :-
    (   word_char(C)
    ->  take_while(word_char, [C | Cs], _Word, Rest), split_words(Rest, Words)
    ;   split_words(Cs, Words)
    ).

word_char(C) :- char_type(C, alnum).

take_while(_, [], [], []) :- !.
take_while(Pred, [C | Cs], [C | Rest], Out) :-
    call(Pred, C),
    take_while(Pred, Cs, Rest, Out).
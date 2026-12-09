% lm.pl -- a bigram language model in Prolog.
%
% Load with:  swipl -q -s src/lm.pl   (or: gprolog --consult-file src/lm.pl)
% Then run:   ?- generate(10, Words).
%            ?- perplexity("Prolog is a logic programming language.", PPL).

:- dynamic ngram/4.

% Resolve data/ngrams.pl relative to the directory of this file, so loading
% works regardless of the caller's working directory (and silences SWI's
% source_search_working_directory deprecation warning).
:- consult("data/ngrams.pl").

% --- helpers --------------------------------------------------------------

sum_list([], 0).
sum_list([X | Xs], S) :- sum_list(Xs, S2), S is X + S2.

% map_snd(Pairs, Values): extract the value of each Key-Value pair.
map_snd([], []).
map_snd([(_, V) | Rest], [V | Vs]) :-
    map_snd(Rest, Vs).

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
    ->  map_snd(Options, Counts), sum_list(Counts, Total),
        rand_int(Total, R), pick_at(R, 0, Options, Next)
    ;   random_word(Next)
    ).

% pick_at(R, Acc, [(W,C)|_], W): picks the option whose cumulative count
% interval contains R.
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
    ->  map_snd(Options, Counts), sum_list(Counts, Total),
        member(W-Cnt, Options),
        P is Cnt / Total
    ;   P = 1.0 / V
    ),
    log(P, LogP),
    Sum2 is Sum + LogP,
    log_prob(Ws, [Prev2, W | CtxRest], Sum2, V).

% --- entry point ----------------------------------------------------------

main :-
    findall(_, ngram(_, _, _, _), Ns), length(Ns, N),
    format("Loading ~d ngram facts~n", [N]),
    vocabulary(Vocab), length(Vocab, VocabSize),
    format("Vocabulary: ~d words~n", [VocabSize]),
    nl,
    format("--- Generation (10 words) ---~n"),
    generate(10, Words),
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

tokenize_words(Text, Words) :-
    % SWI treats "..." as a string term; split_lower expects a list of
    % characters, so convert strings/atoms to char lists first.
    (   string(Text) -> true
    ;   atom(Text)  -> true
    ),
    string_chars(Text, Chars),
    split_lower(Chars, LowerChars),
    split_words(LowerChars, Words).

% Split a char list into lowercase chars (punctuation and spaces kept as-is;
% split_words drops them later).
split_lower([], []).
split_lower([C | Cs], [L | Rest]) :- char_lowercase(C, L), split_lower(Cs, Rest).

% char_lowercase(Char, Lower): maps a character to its lowercase.
% SWI-Prolog represents characters as integer codes; GNU Prolog uses atoms.
% This handles both representations portably using ISO char_code/2.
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

% take_while(Pred, List, WordChars, Rest): collect chars while Pred succeeds.
take_while(_, [], [], []) :- !.
take_while(Pred, [C | Cs], [C | Rest], Out) :-
    call(Pred, C),
    take_while(Pred, Cs, Rest, Out).
% Stop: Pred failed on a non-empty list -> the word ends here.
take_while(_, Cs, [], Cs).
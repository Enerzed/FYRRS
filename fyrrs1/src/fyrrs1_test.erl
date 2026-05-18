-module(fyrrs1_test).
-author("oshurkov_nikita").

-include_lib("eunit/include/eunit.hrl").

test_one_num() -> ?_assertEqual(5, fyrrs1:eval(5)).
test_plus() -> ?_assertEqual(5, fyrrs1:eval(['+', 2, 3])).
test_multiple() -> ?_assertEqual(20, fyrrs1:eval(['*', ['+', 2, 3], 4])).
test_div() -> ?_assertEqual(5.0, fyrrs1:eval(['/', 10, 2])).
test_neg() -> ?_assertEqual(1, fyrrs1:eval(['+', -1, 2])).
test_multiple2() -> ?_assertEqual(5, fyrrs1:eval(['-', ['-', 10, 3], 2])).
test_div0() -> ?_assertEqual({error, division_by_zero}, fyrrs1:eval(['+', ['/', 5, 0], 5])).
test_unknown_op() -> ?_assertError({unknown_operator, '&'}, fyrrs1:eval(['&', 2, 3])).
test_atom() -> ?_assertError(badarg, fyrrs1:eval('a')).
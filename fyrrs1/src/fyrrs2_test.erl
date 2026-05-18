-module(fyrrs2_test).
-author("oshurkov_nikita").

-include_lib("eunit/include/eunit.hrl").

one_num_test() -> ?_assertEqual(5, fyrrs2:eval(5)).
plus_test() -> ?_assertEqual(5, fyrrs2:eval(['+', 2, 3])).
multiple_test() -> ?_assertEqual(20, fyrrs2:eval(['*', ['+', 2, 3], 4])).
div_test() -> ?_assertEqual(5.0, fyrrs2:eval(['/', 10, 2])).
neg_test() -> ?_assertEqual(1, fyrrs2:eval(['+', -1, 2])).
multiple2_test() -> ?_assertEqual(5, fyrrs2:eval(['-', ['-', 10, 3], 2])).
div0_test() -> ?_assertEqual({error, division_by_zero}, fyrrs2:eval(['+', ['/', 5, 0], 5])).
unknown_op_test() -> ?_assertError({unknown_operator, '&'}, fyrrs2:eval(['&', 2, 3])).
atom_test() -> ?_assertError(badarg, fyrrs2:eval('a')).
super_test() -> ?_assertEqual(25.1, fyrrs2:eval(['+', ['*', ['+', 2, 3], ['-', ['-', 10, 3], 2]], ['/', ['+', -1, 2], ['+', ['/', 5, 1], 5]]])).
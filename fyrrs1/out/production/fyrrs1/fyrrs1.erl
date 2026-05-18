-module(fyrrs1).
-author("oshurkov_nikita").

%% API
-export([eval/1]).


eval(Expr) when is_number(Expr) -> Expr;
eval([Op, Left, Right]) when is_atom(Op) ->
  apply_op
  (
    Op,
    eval(Left),
    eval(Right)
  );
eval(_) -> erlang:error(badarg).

apply_op(_, {error,Bug},_) -> {error, Bug};
apply_op(_, _,{error,Bug}) -> {error, Bug};
apply_op('+', L, R) -> L + R;
apply_op('-', L, R) -> L - R;
apply_op('*', L, R) -> L * R;
apply_op('/', _L, 0) -> {error, division_by_zero};
apply_op('/', L, R) -> L / R;
apply_op(Op, _, _) -> erlang:error({unknown_operator, Op}).
-module(fyrrs2).
-author("oshurkov_nikita").

%% API
-export([eval/1]).


eval(Expr) when is_number(Expr) -> Expr;
eval([Op, Left, Right]) ->
  Parent = self(),
  LeftPid  = spawn_link(fun() -> Parent ! {self(), eval(Left)} end),
  RightPid = spawn_link(fun() -> Parent ! {self(), eval(Right)} end),
  apply_op(Op, receive {LeftPid, ResL} -> ResL end, receive {RightPid, ResR} -> ResR end);
eval(_) -> erlang:error(badarg).


apply_op(_, {error,Bug},_) -> {error, Bug};
apply_op(_, _,{error,Bug}) -> {error, Bug};
apply_op('+', L, R) -> L + R;
apply_op('-', L, R) -> L - R;
apply_op('*', L, R) -> L * R;
apply_op('/', _L, 0) -> {error, division_by_zero};
apply_op('/', L, R) -> L / R;
apply_op(Op, _, _) -> erlang:error({unknown_operator, Op}).
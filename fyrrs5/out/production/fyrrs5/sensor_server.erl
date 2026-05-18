%%%-------------------------------------------------------------------
%%% @author oshurkov_nikita
%%% @copyright (C) 2026, <COMPANY>
%%% @doc
%%% @end
%%%-------------------------------------------------------------------
-module(sensor_server).

-behaviour(gen_server).

-export([start_link/1]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2,
  code_change/3]).

-define(SERVER, ?MODULE).

-record(sensor_server_state, {}).

%%%===================================================================
%%% Spawning and gen_server implementation
%%%===================================================================

start_link(RobotNode) ->
  gen_server:start_link({local, ?SERVER}, ?MODULE, [RobotNode], []).

init([RobotNode]) ->
  timer:send_interval(3000, tick),
  {ok, #{robot => RobotNode}}.

handle_call(_Request, _From, State = #sensor_server_state{}) ->
  {reply, ok, State}.

handle_cast(_Request, State = #sensor_server_state{}) ->
  {noreply, State}.

handle_info(tick, State=#{robot := Rob}) ->
  try gen_server:call({robot_server, Rob}, {trash, self()}, 5000) of
    _ ->
      gen_event:notify(logger_event, {trash_detected, node()}),
      ok
  catch
    % Можно перехватить ошибки
    _:_ -> ok
  end,
  {noreply, State}.

terminate(_Reason, _State = #sensor_server_state{}) ->
  ok.

code_change(_OldVsn, State = #sensor_server_state{}, _Extra) ->
  {ok, State}.

%%%===================================================================
%%% Internal functions
%%%===================================================================
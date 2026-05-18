%%%-------------------------------------------------------------------
%%% @author oshurkov_nikita
%%% @copyright (C) 2026, <COMPANY>
%%% @doc
%%% @end
%%%-------------------------------------------------------------------
-module(robot_server).

-behaviour(gen_server).

-export([start_link/0]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2,
  code_change/3]).

-define(SERVER, ?MODULE).

-record(robot_server_state, {nav_node, bag_node}).

%%%===================================================================
%%% Spawning and gen_server implementation
%%%===================================================================

start_link() ->
  gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

init([]) ->
  {ok, #robot_server_state{}}.

handle_call({configure, NavNode, BagNode}, _From, _State) ->
  {reply, ok, #robot_server_state{nav_node=NavNode, bag_node=BagNode}};

handle_call({trash, _SensorPid}, _From, State=#robot_server_state{nav_node=Nav, bag_node=Bag}) ->
  gen_event:notify(logger_event, {robot_action, "Received trash", node()}),
  Result = process_trash(Nav, Bag),
  {reply, Result, State};

handle_call(_Req, _From, State) ->
    {reply, ok, State}.

handle_cast(_Request, State = #robot_server_state{}) ->
  {noreply, State}.

handle_info(_Info, State = #robot_server_state{}) ->
  {noreply, State}.

terminate(_Reason, _State = #robot_server_state{}) ->
  ok.

code_change(_OldVsn, State = #robot_server_state{}, _Extra) ->
  {ok, State}.

%%%===================================================================
%%% Internal functions
%%%===================================================================

process_trash(Nav, Bag) ->
  gen_event:notify(logger_event, {robot_action, "Requesting route to trash", Nav}),
  case safe_call_to(nav_server, Nav, {route, trash}) of
    {ok, {route, trash, _}} ->
      gen_event:notify(logger_event, {robot_action, "Got route to trash", []}),
      timer:sleep(500),
      case safe_call_to(bag_server, Bag, {put}) of
        {ok, full} ->
          gen_event:notify(logger_event, {bag_full, node()}),
          ok = handle_bin(Nav, Bag),
          ok;
        {ok, ok} ->
          gen_event:notify(logger_event, {robot_action, "Trash put ok", []}),
          ok;
        Err ->
          gen_event:notify(logger_event, {robot_action, "Bag put error", Err}),
          {error, {bag_put_failed, Err}}
      end;
    Err ->
      gen_event:notify(logger_event, {robot_action, "Route trash error", Err}),
      {error, {route_trash_failed, Err}}
  end.

handle_bin(Nav, Bag) ->
  gen_event:notify(logger_event, {robot_action, "Going to bin", Nav}),
  case safe_call_to(nav_server, Nav, {route, bin}) of
    {ok, {route, bin, _}} ->
      gen_event:notify(logger_event, {robot_action, "At bin, emptying bag", Bag}),
      timer:sleep(500),
      safe_call_to(bag_server, Bag, {empty}),
      ok;
    Err ->
      gen_event:notify(logger_event, {robot_action, "Route bin error", Err}),
      {error, {route_bin_failed, Err}}
  end.
safe_call_to(ServerName, Node, Msg) ->
  try gen_server:call({ServerName, Node}, Msg, 5000) of
    Reply ->
      {ok, Reply}
  catch
    exit:{timeout, _} ->
      {error, timeout};
    exit:{nodedown, _} ->
      {error, nodedown};
    _:Other ->
      {error, Other}
  end.
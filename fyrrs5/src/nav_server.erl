%%%-------------------------------------------------------------------
%%% @author oshurkov_nikita
%%% @copyright (C) 2026, <COMPANY>
%%% @doc
%%% @end
%%%-------------------------------------------------------------------
-module(nav_server).

-behaviour(gen_server).

-export([start_link/0]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2,
  code_change/3]).

-define(SERVER, ?MODULE).

-record(nav_server_state, {workers :: [atom()], logger :: atom()}).

%%%===================================================================
%%% Spawning and gen_server implementation
%%%===================================================================

start_link() ->
  gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

init([]) ->
  Workers = [nav_worker1, nav_worker2, nav_worker3],
  {ok, #nav_server_state{workers=Workers}}.

handle_call({route, Where}, _From, State=#nav_server_state{workers=Workers}) ->
  From = {1,1},
  To = case Where of
         trash -> {3,4};
         bin   -> {5,5}
       end,
  Route = compute_route(Workers, From, To),
  gen_event:notify(logger_event, {route_provided, Where, node()}),
  {reply, {route, Where, Route}, State};

handle_call(_Req, _From, State) ->
  {reply, ok, State}.

handle_cast(_Request, State = #nav_server_state{}) ->
  {noreply, State}.

handle_info(_Info, State = #nav_server_state{}) ->
  {noreply, State}.

terminate(_Reason, _State = #nav_server_state{}) ->
  ok.

code_change(_OldVsn, State = #nav_server_state{}, _Extra) ->
  {ok, State}.

%%%===================================================================
%%% Internal functions
%%%===================================================================

compute_route([], _, _) -> [];

compute_route([W | Rest], From, To) ->
  try gen_server:call(W, {compute_route, From, To}, 5000) of
    Route -> Route
  catch
    _:_ -> compute_route(Rest, From, To)
  end.
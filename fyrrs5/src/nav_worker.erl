%%%-------------------------------------------------------------------
%%% @author oshurkov_nikita
%%% @copyright (C) 2026, <COMPANY>
%%% @doc
%%% @end
%%%-------------------------------------------------------------------
-module(nav_worker).

-behaviour(gen_server).

-export([start_link/1]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2,
  code_change/3]).

-define(SERVER, ?MODULE).

%%%===================================================================
%%% Spawning and gen_server implementation
%%%===================================================================

start_link(Name) ->
  gen_server:start_link({local, Name}, ?MODULE, [], []).

init([]) ->
  {ok, nav_route_lib}.

handle_call({compute_route, From, To}, _From, LibMod) ->
  Route = LibMod:build_route(From, To),
  {reply, Route, LibMod};

handle_call(_Req, _From, State) ->
  {reply, ok, State}.

handle_cast(_Request, State) ->
  {noreply, State}.

handle_info(_Info, State) ->
  {noreply, State}.

terminate(_Reason, _State) ->
  ok.

code_change(_OldVsn, _OldMod, NewMod) ->
  {ok, NewMod}.
%%%===================================================================
%%% Internal functions
%%%===================================================================

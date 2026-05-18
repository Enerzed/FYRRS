%%%-------------------------------------------------------------------
%%% @author oshurkov_nikita
%%% @copyright (C) 2026, <COMPANY>
%%% @doc
%%% @end
%%%-------------------------------------------------------------------
-module(bag_server).

-behaviour(gen_server).

-export([start_link/1]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2,
  code_change/3]).

-define(SERVER, ?MODULE).

-record(bag_server_state, {}).

%%%===================================================================
%%% Spawning and gen_server implementation
%%%===================================================================

start_link(Max) ->
  gen_server:start_link({local, ?SERVER}, ?MODULE, [Max], []).

init([Max]) ->
  {ok, #{max => Max, vol => 0}}.

handle_call({put}, _From, #{max := Max, vol := Vol} = State) when Vol < Max ->
  NewVol = Vol + 1,
  gen_event:notify(logger_event, {trash_put, NewVol, Max}),
  {reply, ok, State#{vol := NewVol}};

handle_call({put}, _From, State=#{}) ->
  gen_event:notify(logger_event, {bag_full, node()}),
  {reply, full, State};

handle_call({empty}, _From, State=#{}) ->
  gen_event:notify(logger_event, {bag_emptied, node()}),
  {reply, ok, State#{vol := 0}}.

handle_cast(_Request, State = #bag_server_state{}) ->
  {noreply, State}.

handle_info(_Info, State = #bag_server_state{}) ->
  {noreply, State}.

terminate(_Reason, _State = #bag_server_state{}) ->
  ok.

code_change(_OldVsn, State = #bag_server_state{}, _Extra) ->
  {ok, State}.

%%%===================================================================
%%% Internal functions
%%%===================================================================

-module(logger_event).
-behaviour(gen_event).
-export([start_link/1, init/1, handle_event/2, terminate/2]).

start_link(LogFile) ->
  {ok, Pid} = gen_event:start_link({local, ?MODULE}),
  gen_event:add_handler(?MODULE, ?MODULE, [LogFile]),
  {ok, Pid}.

init([LogFile]) ->
  case error_logger:logfile({open, LogFile}) of
    ok -> io:format("Logger opened ~s~n", [LogFile]);
    {error, Reason} -> io:format("Logger FAILED to open ~s: ~p~n", [LogFile, Reason])
  end,
  {ok, #{}}.

handle_event({trash_detected, Node}, State) ->
  error_logger:info_msg("[sensor ~p] Trash detected~n", [Node]),
  {ok, State};

handle_event({route_provided, Where, ToWho}, State) ->
  error_logger:info_msg("[navigator ~p] Route to ~p provided to ~p~n", [node(), Where, ToWho]),
  {ok, State};

handle_event({trash_put, Vol, Max}, State) ->
  error_logger:info_msg("[bag ~p] Trash added, volume ~p/~p~n", [node(), Vol, Max]),
  {ok, State};

handle_event({bag_full, Node}, State) ->
  error_logger:warning_msg("[bag ~p] Bag is full! Notifying robot~n", [Node]),
  {ok, State};

handle_event({bag_emptied, Node}, State) ->
  error_logger:info_msg("[bag ~p] Emptied~n", [Node]),
  {ok, State};

handle_event({robot_action, Action, Info}, State) ->
  error_logger:info_msg("[robot ~p] ~s ~p~n", [node(), Action, Info]),
  {ok, State};

handle_event(_, State) ->
  {ok, State}.

terminate(_Arg, _State) ->
  error_logger:logfile(close),
  ok.
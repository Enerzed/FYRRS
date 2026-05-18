-module(bag_sup).
-behaviour(supervisor).

-export([start_link/1, init/1]).

start_link(Max) ->
  supervisor:start_link({local, ?MODULE}, ?MODULE, [Max]).

init([Max]) ->
  SupFlags = #{strategy => one_for_one, intensity => 10, period => 5},
  Children = [
    #{id => logger,
      start => {logger_event, start_link, ["log_bag.txt"]},
      restart => permanent, type => worker, modules => [logger_event]},
    #{id => bag_server,
      start => {bag_server, start_link, [Max]},
      restart => permanent, type => worker, modules => [bag_server]}
  ],
  {ok, {SupFlags, Children}}.
-module(nav_sup).
-behaviour(supervisor).
-export([start_link/0, init/1]).

start_link() ->
  supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
  SupFlags = #{strategy => one_for_one, intensity => 10, period => 5},
  Children = [
    #{id => logger, start => {logger_event, start_link, ["log_nav.txt"]},
      restart => permanent, type => worker, modules => [logger_event]},
    #{id => nav_server, start => {nav_server, start_link, []},
      restart => permanent, type => worker, modules => [nav_server]},
    #{id => nav_worker1, start => {nav_worker, start_link, [nav_worker1]},
      restart => permanent, type => worker, modules => [nav_worker]},
    #{id => nav_worker2, start => {nav_worker, start_link, [nav_worker2]},
      restart => permanent, type => worker, modules => [nav_worker]},
    #{id => nav_worker3, start => {nav_worker, start_link, [nav_worker3]},
      restart => permanent, type => worker, modules => [nav_worker]}
  ],
  {ok, {SupFlags, Children}}.
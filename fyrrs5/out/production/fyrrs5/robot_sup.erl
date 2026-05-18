-module(robot_sup).
-behaviour(supervisor).

-export([start_link/0, init/1]).

start_link() ->
  supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
  SupFlags = #{strategy => one_for_one, intensity => 10, period => 5},
  Children = [
    #{id => logger, start => {logger_event, start_link, ["log_robot.txt"]},
      restart => permanent, type => worker, modules => [logger_event]},
    #{id => robot, start => {robot_server, start_link, []},
      restart => permanent, type => worker, modules => [robot_server]}
  ],
  {ok, {SupFlags, Children}}.
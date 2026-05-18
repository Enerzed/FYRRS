-module(sensor_sup).
-behaviour(supervisor).

-export([start_link/1, init/1]).

start_link(RobotNode) ->
  supervisor:start_link({local, ?MODULE}, ?MODULE, [RobotNode]).

init([RobotNode]) ->
  SupFlags = #{strategy => one_for_one, intensity => 10, period => 5},
  Children = [
    #{id => logger,
      start => {logger_event, start_link, ["log_sensor.txt"]},
      restart => permanent, type => worker, modules => [logger_event]},
    #{id => sensor_server,
      start => {sensor_server, start_link, [RobotNode]},
      restart => permanent, type => worker, modules => [sensor_server]}
  ],
  {ok, {SupFlags, Children}}.
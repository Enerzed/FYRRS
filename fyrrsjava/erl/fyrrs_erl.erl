-module(fyrrs_erl).
-export([start_navigator/0, start_robot/0, robot/3, navigator/0]).

start_navigator() ->
  Nav = spawn(?MODULE, navigator, []),
  global:register_name(navigator, Nav),
  io:format("[navigator] Started on ~p, global name 'navigator'~n", [node()]),
  RobotNode = 'robot_node@MacBook-Air-Osurkov.local',
  net_adm:ping(RobotNode),
  timer:sleep(infinity).

navigator() ->
  receive
    {route, Where, Robot} ->
      io:format("[navigator ~p] Route to ~p~n", [self(), Where]),
      Robot ! {route, Where, [1,2,3], self()},
      navigator()
  end.

start_robot() ->
  Robot = spawn(?MODULE, robot, [undefined, undefined, normal]),
  global:register_name(robot, Robot),
  io:format("[robot] Started on ~p, global name 'robot'~n", [node()]),
  NavNode = 'nav_node@MacBook-Air-Osurkov.local',
  BagNode = 'bag_node@MacBook-Air-Osurkov.local',
  net_adm:ping(NavNode),
  net_adm:ping(BagNode),
  timer:sleep(infinity).

robot(_Nav, _Bag, normal) ->
  NavPid = get_navigator(),
  BagPid = get_bag(),
  io:format("[robot] Ready: Nav=~p, Bag=~p~n", [NavPid, BagPid]),
  robot_loop(NavPid, BagPid, normal).

robot_loop(Nav, Bag, normal) ->
  receive
    {trash, Sensor} ->
      io:format("[robot ~p] Requesting route to trash~n", [self()]),
      Nav ! {route, trash, self()},
      robot_loop(Nav, Bag, waiting_route);
    {bag_full, BagPid} ->
      io:format("[robot ~p] Bag full! Going to bin~n", [self()]),
      Nav ! {route, bin, self()},
      robot_loop(Nav, BagPid, waiting_route_to_bin)
  end;

robot_loop(Nav, Bag, waiting_route) ->
  receive
    {route, trash, Way, Nav} ->
      io:format("[robot ~p] Got route, moving to trash~n", [self()]),
      timer:sleep(1000),
      io:format("[robot ~p] At trash, grabbing...~n", [self()]),
      Bag ! {put, self()},
      robot_loop(Nav, Bag, normal)
  end;

robot_loop(Nav, Bag, waiting_route_to_bin) ->
  receive
    {route, bin, Way, Nav} ->
      io:format("[robot ~p] Got route to bin, moving~n", [self()]),
      timer:sleep(1000),
      io:format("[robot ~p] At bin, emptying bag~n", [self()]),
      Bag ! {empty, self()},
      robot_loop(Nav, Bag, normal)
  end.

get_navigator() ->
  case global:whereis_name(navigator) of
    undefined ->
      io:format("[robot] Waiting for navigator...~n"),
      timer:sleep(1000),
      get_navigator();
    Pid ->
      io:format("[robot] Navigator found: ~p~n", [Pid]),
      Pid
  end.

get_bag() ->
  case global:whereis_name(bag) of
    undefined ->
      io:format("[robot] Waiting for bag...~n"),
      timer:sleep(1000),
      get_bag();
    Pid ->
      io:format("[robot] Bag found: ~p~n", [Pid]),
      Pid
  end.
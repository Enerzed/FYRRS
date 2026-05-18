-module(fyrrs_3).
-author("oshurkov_nikita").

%% Nav = spawn(fun()-> fyrrs_3:navigator() end).
%% global:register_name(navigator, Nav).

%% net_adm:ping('node1@MacBook-Air-Osurkov.local').
%% Nav = global:whereis_name(navigator).
%% Robot = spawn(fun()->fyrrs_3:robot(Nav, undefined, normal) end).
%% global:register_name(robot, Robot).

%% net_adm:ping('node2@MacBook-Air-Osurkov.local').
%% Robot = global:whereis_name(robot).
%% Bag = spawn(fun()-> fyrrs_3:bag(Robot, 3, 0) end).
%% Robot ! {set_bag, Bag}.

%% net_adm:ping('node2@MacBook-Air-Osurkov.local').
%% Robot = global:whereis_name(robot).
%% spawn(fun()-> fyrrs_3:sensor(Robot) end).

%% API
-export([main/0, sensor/1, robot/3, navigator/0, bag/3]).

main() ->
  Nav = spawn(?MODULE, navigator, []),
  Robot = spawn(?MODULE, robot, [Nav, undefined, normal]),
  Bag = spawn(?MODULE, bag, [Robot, 3, 0]),
  Robot ! {set_bag, Bag},
  spawn(?MODULE, sensor, [Robot]),
  timer:sleep(infinity).

%% Датчик: каждые 3 секунды сообщает роботу о мусоре
sensor(Robot) ->
  timer:sleep(3000),
  io:format("[sensor ~p] Trash!~n", [self()]),
  Robot ! {trash, self()},
  sensor(Robot).

%% Робот: ждет сообщение о мусоре или полном мешке
robot(Nav, Bag, normal) ->
  receive
    {set_bag, NewBag} ->
      robot(Nav, NewBag, normal);
    {trash, _Sensor} ->
      io:format("[robot ~p] Requesting route to trash~n", [self()]),
      Nav ! {route, trash, self()},
      robot(Nav, Bag, waiting_route);
    {bag_full, Bag} ->
      io:format("[robot ~p] Bag full! Going to bin~n", [self()]),
      Nav ! {route, bin, self()},
      robot(Nav, Bag, waiting_route_to_bin)
  end;

%% Робот: ждет маршрут до мусора
robot(Nav, Bag, waiting_route) ->
  receive
    {route, trash, Way, Nav} ->
      io:format("[robot ~p] Got route, moving to trash~n", [self()]),
      timer:sleep(1000),
      io:format("[robot ~p] At trash, grabbing...~n", [self()]),
      Bag ! {put, self()},
      robot(Nav, Bag, normal)
  end;

%% Робот: ждем маршрут до урны
robot(Nav, Bag, waiting_route_to_bin) ->
  receive
    {route, bin, Way, Nav} ->
      io:format("[robot ~p] Got route to bin, moving~n", [self()]),
      timer:sleep(1000),
      io:format("[robot ~p] At bin, emptying bag~n", [self()]),
      Bag ! {empty, self()},
      robot(Nav, Bag, normal)
  end.

%% Навигатор: сообщает маршрут
navigator() ->
  receive
    {route, Where, Robot} ->
      io:format("[navigator ~p] Route to ~p~n", [self(), Where]),
      Robot ! {route, Where, [1,2,3], self()},
      navigator()
  end.

%% Мешок: считает мусор
bag(Robot, Max, Vol) ->
  receive
    {put, Robot} when Vol < Max ->
      NewVol = Vol + 1,
      io:format("[bag ~p] Trash added, volume ~p/~p~n", [self(), NewVol, Max]),
      bag(Robot, Max, NewVol);
    {put, Robot} when Vol =:= Max ->
      io:format("[bag ~p] Bag is full! Notifying robot~n", [self()]),
      Robot ! {bag_full, self()},
      bag(Robot, Max, Vol);
    {empty, Robot} ->
      io:format("[bag ~p] Emptied~n", [self()]),
      bag(Robot, Max, 0)
  end.
%%%-------------------------------------------------------------------
%%% @author oshurkov_nikita
%%% @copyright (C) 2026, <COMPANY>
%%% @doc
%%% @end
%%%-------------------------------------------------------------------
-module(robot_app).

-behaviour(application).

-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
  {ok, SupPid} = robot_sup:start_link(),
  {ok, NavNode} = application:get_env(robot, nav_node),
  {ok, BagNode} = application:get_env(robot, bag_node),
  gen_server:call(robot_server, {configure, NavNode, BagNode}),
  {ok, SupPid}.

stop(_State) ->
  ok.

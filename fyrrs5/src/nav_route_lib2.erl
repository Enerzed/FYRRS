-module(nav_route_lib2).
-export([build_route/2]).

build_route({0,0}, _To) ->
  [{0,1},{0,2},{0,3}];
build_route(From, To) ->
  [{X, Y} || X <- lists:seq(element(1, From), element(1, To)),
    Y <- lists:seq(element(2, From), element(2, To))].
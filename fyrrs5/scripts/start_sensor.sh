#!/bin/bash
cd "$(dirname "$0")"
erl -sname sensor -setcookie secret -pa ../out/production/fyrrs5 -eval "
    application:set_env(sensor, robot_node, 'robot@MacBook-Air-Osurkov'),
    application:start(sensor)
"
#!/bin/bash
cd "$(dirname "$0")"
erl -sname bag -setcookie secret -pa ../out/production/fyrrs5 -eval "application:set_env(bag, max, 3), application:start(bag)"
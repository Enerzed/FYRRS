#!/bin/bash
cd "$(dirname "$0")"
erl -sname robot -setcookie secret -pa ../out/production/fyrrs5 -eval "application:start(robot)"
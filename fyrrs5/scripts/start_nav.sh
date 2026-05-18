#!/bin/bash
cd "$(dirname "$0")"
erl -sname nav -setcookie secret -pa ../out/production/fyrrs5 -eval "application:start(nav)"
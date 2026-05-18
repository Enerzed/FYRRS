#!/bin/bash
cd "$(dirname "$0")"
erl -name robot_node@MacBook-Air-Osurkov.local -setcookie secret -pa ../erl -eval "fyrrs_erl:start_robot()."
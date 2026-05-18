#!/bin/bash

# Определяем абсолютный путь к директории скрипта
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

osascript -e "tell application \"Terminal\" to do script \"cd '$SCRIPT_DIR' && ./start_nav.sh\""
osascript -e "tell application \"Terminal\" to do script \"cd '$SCRIPT_DIR' && ./start_robot.sh\""
osascript -e "tell application \"Terminal\" to do script \"cd '$SCRIPT_DIR' && ./start_sensor.sh\""
osascript -e "tell application \"Terminal\" to do script \"cd '$SCRIPT_DIR' && ./start_bag.sh\""
#!/bin/bash
cd "$(dirname "$0")"
CLASSES_DIR="../out/production/fyrrsjava"
JAR_PATH="/System/Volumes/Data/usr/local/Cellar/erlang/28.4.2/lib/erlang/lib/jinterface-1.15/priv/OtpErlang.jar"
java -cp "$CLASSES_DIR:$JAR_PATH" SensorMain sensor_node@MacBook-Air-Osurkov.local robot_node@MacBook-Air-Osurkov.local
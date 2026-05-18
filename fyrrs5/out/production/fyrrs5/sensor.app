{application, sensor,
  [{description, "Sensor subsystem"},
    {vsn, "1.0"},
    {modules, [sensor_app, sensor_sup, sensor_server, logger_event]},
    {registered, [sensor_server, sensor_sup, logger_event]},
    {applications, [kernel, stdlib]},
    {mod, {sensor_app, []}},
    {env, [
      {robot_node, 'robot@MacBook-Air-Osurkov'}
    ]}
  ]}.
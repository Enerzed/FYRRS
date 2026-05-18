{application, robot,
  [{description, "Robot subsystem"},
    {vsn, "1.0"},
    {modules, [robot_app, robot_sup, robot_server, logger_event]},
    {registered, [robot_server, logger_event, robot_sup]},
    {applications, [kernel, stdlib]},
    {mod, {robot_app, []}},
    {env, [
      {nav_node, 'nav@MacBook-Air-Osurkov'},
      {bag_node, 'bag@MacBook-Air-Osurkov'}
    ]}
  ]}.
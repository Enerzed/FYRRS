{application, nav,
  [{description, "Navigator subsystem"},
    {vsn, "1.0"},
    {modules, [nav_app, nav_sup, nav_server, nav_worker, nav_route_lib, logger_event]},
    {registered, [nav_server, nav_worker1, nav_worker2, nav_worker3, nav_sup, logger_event]},
    {applications, [kernel, stdlib]},
    {mod, {nav_app, []}},
    {env, []}
  ]}.
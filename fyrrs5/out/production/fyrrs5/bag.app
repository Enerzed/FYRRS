{application, bag,
  [{description, "Bag subsystem"},
    {vsn, "1.0"},
    {modules, [bag_app, bag_sup, bag_server, logger_event]},
    {registered, [bag_server, bag_sup, logger_event]},
    {applications, [kernel, stdlib]},
    {mod, {bag_app, []}},
    {env, [
      {max, 3}
    ]}
  ]}.
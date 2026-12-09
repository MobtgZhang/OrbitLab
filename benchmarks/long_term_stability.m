function histories = long_term_stability(names,dt,periods)
  circle = scenario_twobody();
  histories = cell(1,numel(names));
  period = 2*pi;
  for method = 1:numel(names)
    max_step = 0.25;
    output_step = min(dt,max_step);
    if (! integrator_info(names{method}).fixed_step), output_step = max_step; endif
    stride = min(max(1,floor(periods/4)),max(1,floor(0.25/output_step)));
    options = struct('integrator',names{method},'dt',dt,'max_step',max_step,'t_end',periods*period, ...
                     'output_stride',stride);
    history = simulate(circle,options);
    if (! strcmp(history.status,'success')), error('OrbitLab:BenchmarkFailed','%s',history.reason); endif
    energy = history.invariants.energy;
    momentum = history.invariants.angular_momentum(:,3);
    phase = unwrap(atan2(history.y(:,2),history.y(:,1)));
    radius = hypot(history.y(:,1),history.y(:,2));
    histories{method} = struct('t',history.t,'state',history.y,'status',history.status, ...
                               'energy',abs(energy-energy(1))/abs(energy(1)), ...
                               'momentum',abs(momentum-momentum(1))/abs(momentum(1)), ...
                               'signed_energy',(energy-energy(1))/abs(energy(1)), ...
                               'signed_momentum',(momentum-momentum(1))/abs(momentum(1)), ...
                               'radius_error',radius-1,'phase',phase-history.t,'stats',history.stats);
  endfor
endfunction

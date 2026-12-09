function histories = long_term_stability(names,dt,periods)
  circle = scenario_twobody();
  histories = cell(1,numel(names));
  period = 2*pi;
  for method = 1:numel(names)
    stride = min(max(1,floor(periods/4)),max(1,floor(0.25/dt)));
    options = struct('integrator',names{method},'dt',dt,'max_step',0.25,'t_end',periods*period, ...
                     'output_stride',stride);
    history = simulate(circle,options);
    if (! strcmp(history.status,'success')), error('OrbitLab:BenchmarkFailed','%s',history.reason); endif
    energy = history.invariants.energy;
    momentum = history.invariants.angular_momentum(:,3);
    phase = unwrap(atan2(history.y(:,2),history.y(:,1)));
    histories{method} = struct('t',history.t,'state',history.y,'status',history.status, ...
                               'energy',abs(energy-energy(1))/abs(energy(1)), ...
                               'momentum',abs(momentum-momentum(1))/abs(momentum(1)), ...
                               'phase',phase-history.t,'stats',history.stats);
  endfor
endfunction

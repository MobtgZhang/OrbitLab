function data = integrator_accuracy(config)
  names = {'euler','symplectic_euler','rk2','rk4','verlet','leapfrog','rk45','yoshida4'};
  intervals = [24,48,96,192];
  duration = 1.1;
  eccentric = scenario_twobody(0.6);
  reference = kepler_universal(eccentric.positions,eccentric.velocities,duration,1);
  costs = NaN(numel(intervals),numel(names));
  timings = costs;
  errors = costs;
  orders = NaN(1,numel(names));
  reversibility = orders;
  repeats = 3;
  for method = 1:numel(names)
    for trial = 1:numel(intervals)
      opts = struct('t_end',duration,'max_step',duration/intervals(trial), ...
                    'dt',duration/intervals(trial),'integrator',names{method}, ...
                    'rtol',0.1,'atol',1e-5,'output_stride',intervals(trial));
      sample_seconds = zeros(repeats,1);
      for repeat = 1:repeats
        result = completed_run(eccentric,opts);
        sample_seconds(repeat) = result.stats.seconds;
      endfor
      errors(trial,method) = norm(result.y(end,1:3)-reference);
      costs(trial,method) = result.stats.force_calls;
      timings(trial,method) = median(sample_seconds);
    endfor
    fitted = polyfit(log(duration./intervals(2:end)),log(errors(2:end,method)),1);
    orders(method) = fitted(1);
    restarted = eccentric;
    restarted.positions = result.y(end,1:3);
    restarted.velocities = result.y(end,4:6);
    opts.t_start = duration;
    opts.t_end = 0;
    backward = completed_run(restarted,opts);
    reversibility(method) = norm(backward.y(end,:)-[eccentric.positions,eccentric.velocities]);
  endfor
  histories = long_term_stability(names,config.dt,config.periods);
  steps = duration./intervals(:);
  budgets = match_budgets([1e-2;1e-4;1e-6],steps,errors,costs,timings);
  data = struct('methods',{names},'step',steps,'orders',orders,'cost',costs,'timing_repeats',repeats, ...
                'seconds',timings,'error',errors,'reversibility',reversibility,'histories',{histories});
  data.budgets = budgets;
  data.stability = oscillator_stability(names);
  data.periapsis = periapsis_stress();
  [sorted_calls, indices] = sortrows([costs(:),errors(:)],[1,2]);
  best = [true; sorted_calls(2:end,2)<cummin(sorted_calls(1:end-1,2))];
  data.pareto = [costs(indices(best)),errors(indices(best))];
endfunction

function result = completed_run(system,options)
  result = simulate(system,options);
  if (! strcmp(result.status,'success')), error('OrbitLab:BenchmarkFailed','%s',result.reason); endif
endfunction

function study = match_budgets(budgets,steps,errors,costs,timings)
  missing = NaN(numel(budgets),columns(errors));
  study = struct('limit',budgets,'step',missing,'error',missing,'force_calls',missing,'seconds',missing);
  for budget = 1:numel(budgets)
    for method = 1:columns(errors)
      passing = find(errors(:,method)<=budgets(budget));
      if (isempty(passing)), continue; endif
      [~,fastest] = min(timings(passing,method));
      trial = passing(fastest);
      study.step(budget,method) = steps(trial);
      study.error(budget,method) = errors(trial,method);
      study.force_calls(budget,method) = costs(trial,method);
      study.seconds(budget,method) = timings(trial,method);
    endfor
  endfor
endfunction

function study = oscillator_stability(names)
  steps = (0.01:0.01:3).';
  rho = zeros(numel(steps),numel(names));
  rhs = @(time,state) [state(2);-state(1)];
  accel = @(position) -position;
  for method = 1:numel(names)
    for trial = 1:numel(steps)
      first = integration_step(names{method},rhs,accel,0,[1;0],steps(trial));
      second = integration_step(names{method},rhs,accel,0,[0;1],steps(trial));
      rho(trial,method) = max(abs(eig([first,second])));
    endfor
  endfor
  limit = zeros(1,numel(names));
  for method = 1:numel(names)
    first_unstable = find(rho(:,method)>1+1e-10,1);
    if (isempty(first_unstable)), first_unstable = numel(steps)+1; endif
    grid = [0;steps];
    limit(method) = grid(first_unstable);
  endfor
  study = struct('step',steps,'spectral_radius',rho,'last_step_before_growth',limit);
endfunction

function study = periapsis_stress()
  eccentricity = 0.95;
  system = scenario_twobody(eccentricity);
  half_window = 1.5;
  [system.positions,system.velocities] = kepler_universal(system.positions,system.velocities,-half_window,1);
  options = struct('dt',0.15,'t_end',2*half_window,'rtol',1e-10,'atol',1e-12);
  methods = {'rk4','verlet','yoshida4','rk45'};
  time = cell(1,numel(methods)+1);
  position = time;
  for method = 1:numel(methods)
    options.integrator = methods{method};
    run = completed_run(system,options);
    time{method} = run.t;
    position{method} = run.y(:,1:3);
  endfor
  start = [system.positions,system.velocities].';
  reference_options = odeset('RelTol',1e-12,'AbsTol',1e-13);
  [time{end},reference] = ode45(@(time,state) two_body(time,state,1),[0,options.t_end],start,reference_options);
  position{end} = reference(:,1:3);
  errors = time;
  for method = 1:numel(time)
    exact = kepler_universal(system.positions,system.velocities,time{method},1);
    errors{method} = vecnorm(position{method}-exact,2,2);
  endfor
  time = cellfun(@(samples) samples-half_window,time,'UniformOutput',false);
  study = struct('e',eccentricity,'nominal_step',options.dt,'time',{time}, ...
                 'position_error',{errors},'methods',{[methods,{'ode45'}]});
endfunction

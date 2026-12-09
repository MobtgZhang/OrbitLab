function data = integrator_accuracy(config)
  names = {'euler','symplectic_euler','rk2','rk4','verlet','leapfrog','rk45','yoshida4'};
  intervals = [24,48,96,192,384,768];
  fit_rows = 2:4;
  duration = 1.1;
  eccentric = scenario_twobody(0.6);
  reference = kepler_universal(eccentric.positions,eccentric.velocities,duration,1);
  costs = NaN(numel(intervals),numel(names));
  timings = costs;
  errors = costs;
  orders = NaN(1,numel(names));
  reversibility = orders;
  return_errors = errors;
  repeats = 3;
  initial = [eccentric.positions,eccentric.velocities].';
  rhs = @(time,state) two_body(time,state,1);
  accel = @(position) central_acceleration(position,1);
  for method = 1:numel(names)
    for trial = 1:numel(intervals)
      sample_seconds = zeros(repeats,1);
      step = duration/intervals(trial);
      for repeat = 1:repeats
        [finish,costs(trial,method),sample_seconds(repeat)] = ...
          fixed_grid(names{method},rhs,accel,initial,0,step,intervals(trial));
      endfor
      errors(trial,method) = norm(finish(1:3)-reference.');
      timings(trial,method) = median(sample_seconds);
      returned = fixed_grid(names{method},rhs,accel,finish,duration,-step,intervals(trial));
      return_errors(trial,method) = norm(returned-initial);
    endfor
    fitted = polyfit(log(duration./intervals(fit_rows)),log(errors(fit_rows,method)),1);
    orders(method) = fitted(1);
    reversibility(method) = return_errors(fit_rows(end),method);
  endfor
  histories = long_term_stability(names,config.dt,config.periods);
  steps = duration./intervals(:);
  budgets = match_budgets([1e-2;1e-4;1e-6],steps,errors,costs,timings);
  data = struct('methods',{names},'step',steps,'orders',orders,'cost',costs,'timing_repeats',repeats, ...
                'seconds',timings,'error',errors,'reversibility',reversibility,'histories',{histories}, ...
                'fit_rows',fit_rows,'local_orders',-diff(log2(errors),1,1), ...
                'return_errors',return_errors,'duration',duration,'intervals',intervals);
  data.budgets = budgets;
  data.stability = oscillator_stability(names);
  data.periapsis = periapsis_stress();
  data.pareto = pareto_front(costs,errors);
  data.time_pareto = pareto_front(timings,errors);
endfunction

function [state,calls,seconds] = fixed_grid(method,rhs,accel,state,start,step,count)
  timer = tic();
  calls = 0;
  for index = 0:count-1
    [state,used] = integration_step(method,rhs,accel,start+index*step,state,step);
    calls += used;
  endfor
  seconds = toc(timer);
endfunction

function front = pareto_front(cost,error_values)
  sorted = sortrows([cost(:),error_values(:)],[1,2]);
  distinct = sorted([true;diff(sorted(:,1))>0],:);
  best = [true; distinct(2:end,2)<cummin(distinct(1:end-1,2))];
  front = distinct(best,:);
endfunction

function result = completed_run(system,options)
  result = simulate(system,options);
  if (! strcmp(result.status,'success')), error('OrbitLab:BenchmarkFailed','%s',result.reason); endif
endfunction

function study = match_budgets(budgets,steps,errors,costs,timings)
  missing = NaN(numel(budgets),columns(errors));
  study = struct('limit',budgets,'step',missing,'error',missing,'force_calls',missing,'seconds',missing, ...
                 'min_force_calls',missing,'min_force_step',missing);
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
      [study.min_force_calls(budget,method),cheapest] = min(costs(passing,method));
      study.min_force_step(budget,method) = steps(passing(cheapest));
    endfor
  endfor
endfunction

function study = oscillator_stability(names)
  steps = (0.01:0.01:3).';
  rho = zeros(numel(steps),numel(names));
  determinant = rho;
  rhs = @(time,state) [state(2);-state(1)];
  accel = @(position) -position;
  for method = 1:numel(names)
    for trial = 1:numel(steps)
      first = integration_step(names{method},rhs,accel,0,[1;0],steps(trial));
      second = integration_step(names{method},rhs,accel,0,[0;1],steps(trial));
      map = [first,second];
      rho(trial,method) = max(abs(eig(map)));
      determinant(trial,method) = det(map);
    endfor
  endfor
  limit = zeros(1,numel(names));
  for method = 1:numel(names)
    first_unstable = find(rho(:,method)>1+1e-10,1);
    if (isempty(first_unstable)), first_unstable = numel(steps)+1; endif
    grid = [0;steps];
    limit(method) = grid(first_unstable);
  endfor
  stability_limit = [0,2,0,sqrt(8),2,2,0,0];
  for method = [7,8]
    upper = limit(method)+0.01;
    stability_limit(method) = fzero(@(step) growth_boundary(names{method},rhs,accel,step),[limit(method),upper]);
  endfor
  study = struct('step',steps,'spectral_radius',rho,'determinant',determinant, ...
                 'last_step_before_growth',limit,'stability_limit',stability_limit);
endfunction

function value = growth_boundary(method,rhs,accel,step)
  first = integration_step(method,rhs,accel,0,[1;0],step);
  second = integration_step(method,rhs,accel,0,[0;1],step);
  map = [first,second];
  if (strcmp(method,'yoshida4'))
    value = abs(trace(map))/2-1;
  else
    value = abs(first(1)+1i*first(2))-1;
  endif
endfunction

function study = periapsis_stress()
  eccentricity = 0.95;
  system = scenario_twobody(eccentricity);
  % Hold the semimajor axis at 1 DU so the periapsis radius is 1-e.
  periapsis_radius = 1-eccentricity;
  periapsis_speed = sqrt((1+eccentricity)/periapsis_radius);
  system.positions = [periapsis_radius,0,0];
  system.velocities = [0,periapsis_speed,0];
  system.units = 'normalized (semimajor axis=1, GM=1)';
  half_window = 0.9;
  [system.positions,system.velocities] = kepler_universal(system.positions,system.velocities,-half_window,1);
  options = struct('dt',0.15,'t_end',2*half_window,'rtol',1e-10,'atol',1e-12);
  methods = {'rk4','verlet','yoshida4','rk45'};
  time = cell(1,numel(methods)+1);
  position = time;
  stats = cell(1,numel(methods));
  for method = 1:numel(methods)
    options.integrator = methods{method};
    run = completed_run(system,options);
    time{method} = run.t;
    position{method} = run.y(:,1:3);
    stats{method} = run.stats;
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
  passage_time = periapsis_radius/periapsis_speed;
  reference_time = linspace(-0.48,0.48,480).';
  reference_track = kepler_universal(system.positions,system.velocities,reference_time+half_window,1);
  study = struct('e',eccentricity,'nominal_step',options.dt,'time',{time}, ...
                 'position_error',{errors},'position',{position},'methods',{[methods,{'ode45'}]}, ...
                 'reference_time',reference_time,'reference_track',reference_track, ...
                 'radius',periapsis_radius,'passage_time',passage_time,'stats',{stats});
endfunction

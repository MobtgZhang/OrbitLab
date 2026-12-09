function result = propagate(rhs, initial, options, accel)
  if (nargin < 4), accel = []; endif
  options = defaults(options, struct('integrator','rk45','dt',0.01,'t_start',0,'t_end',1, ...
                    'rtol',1e-9,'atol',1e-11,'max_steps',1e7,'output_stride',1, ...
                    'max_step',Inf,'events',[]));
  info = integrator_info(options.integrator);
  validateattributes(initial, {'numeric'}, {'real','finite','vector','nonempty'});
  for key = {'t_start','t_end','dt','rtol','atol','max_step','max_steps','output_stride'}
    validateattributes(options.(key{1}), {'numeric'}, {'scalar','real','nonnan'});
  endfor
  if (! all(isfinite([options.t_start, options.t_end, options.dt, options.rtol, options.atol, ...
                      options.max_steps, options.output_stride])) || ...
      min([options.dt, options.rtol, options.atol, options.max_step]) <= 0 || ...
      min([options.max_steps, options.output_stride]) < 1 || ...
      fix(options.max_steps) != options.max_steps || fix(options.output_stride) != options.output_stride)
    error('OrbitLab:InvalidOptions', 'Invalid step, tolerance, interval, or sampling interval');
  endif
  if (info.symplectic_split && (isempty(accel) || mod(numel(initial), 2)))
    error('OrbitLab:IncompatibleIntegrator', '%s requires a separable position-only force', info.name);
  endif
  if (strcmp(info.name, 'yoshida4') && ! isempty(options.events))
    error('OrbitLab:IncompatibleEvents', 'Yoshida negative substeps do not support event searches');
  endif
  timer = tic();
  time = options.t_start;
  stop = options.t_end;
  direction = sign(stop-time);
  step_size = min(options.dt, options.max_step);
  intervals = ceil(abs(stop-time) / step_size);
  if (info.fixed_step && intervals > 0), step_size = abs(stop-time)/intervals; endif
  state = initial(:);
  capacity = min(8192, max(2, ceil(intervals/options.output_stride)+1));
  times = zeros(capacity, 1);
  states = zeros(capacity, numel(state));
  count = 1;
  times(count) = time;
  states(count,:) = state.';
  calls = 0;
  accepts = 0;
  rejects = 0;
  status = 'success';
  reason = '';
  events = struct('time',{},'state',{},'index',{});
  monitor = options.events;
  if (! isempty(monitor))
    [previous, terminal, sense] = monitor(time, state);
  endif
  while (direction*(stop-time) > 0)
    if (accepts + rejects >= options.max_steps)
      status = 'failed'; reason = 'Step budget exhausted'; break;
    endif
    if (info.fixed_step)
      target = options.t_start + direction * (accepts+1)*step_size;
      if (accepts+1 == intervals), target = stop; endif
    else
      target = time + direction*step_size;
      if (direction*(target-stop) > 0), target = stop; endif
    endif
    step = target-time;
    if (step == 0)
      status = 'failed'; reason = 'Step reached machine resolution'; break;
    endif
    try
      [next, used, defect] = integration_step(info.name, rhs, accel, time, state, step);
    catch err
      if (! strcmp(err.identifier, 'OrbitLab:Singularity')), rethrow(err); endif
      status = 'failed'; reason = err.message; break;
    end_try_catch
    calls += used;
    if (! info.fixed_step)
      scale = options.atol + options.rtol * max(abs(state), abs(next));
      estimate = sqrt(mean((defect./scale).^2));
      if (! isfinite(estimate)), estimate = Inf; endif
      step_size = min(options.max_step, abs(step)*min(5, max(0.1, 0.9*estimate^(-1/5))));
      if (estimate > 1), rejects += 1; continue; endif
    endif
    if (! all(isfinite(next)))
      status = 'failed'; reason = 'Nonfinite state'; break;
    endif
    accepts += 1;
    if (! isempty(monitor))
      [current, terminal, sense] = monitor(target, next);
      crossing = find(((previous < 0 & current >= 0 & sense >= 0) | ...
                       (previous > 0 & current <= 0 & sense <= 0)));
      if (! isempty(crossing))
        start_rate = rhs(time, state);
        end_rate = rhs(target, next);
        calls += 2;
        dense = @(fraction) hermite_state(fraction, state, next, step*start_rate, step*end_rate);
        fractions = zeros(numel(crossing), 1);
        for hit = 1:numel(crossing)
          fractions(hit) = fzero(@(fraction) event_component(monitor, crossing(hit), ...
                                   time+fraction*step, dense(fraction)), [0, 1]);
        endfor
        [~, order] = sort(fractions);
        for hit = order(:).'
          event_time = time + fractions(hit)*step;
          event_state = dense(fractions(hit));
          events(end+1) = struct('time',event_time,'state',event_state,'index',crossing(hit));
          if (terminal(crossing(hit)))
            target = event_time;
            next = event_state;
            status = 'terminated'; reason = 'Terminal event'; break;
          endif
        endfor
      endif
      previous = current;
    endif
    time = target;
    state = next;
    if (mod(accepts, options.output_stride) == 0 || time == stop || strcmp(status, 'terminated'))
      count += 1;
      times(count) = time;
      states(count,:) = state.';
    endif
    if (strcmp(status, 'terminated')), break; endif
  endwhile
  if (times(count) != time)
    count += 1;
    times(count) = time;
    states(count,:) = state.';
  endif
  stats = struct('accepted_steps',accepts,'rejected_steps',rejects,'force_calls',calls,'seconds',toc(timer));
  result = struct('t',times(1:count),'y',states(1:count,:), 'events',events, ...
                  'stats',stats,'status',status,'reason',reason,'integrator',info);
endfunction

function value = hermite_state(frac, start, finish, start_rate, end_rate)
  value = (1-frac)^2*((1+2*frac)*start+frac*start_rate) + ...
          frac^2*((3-2*frac)*finish+(frac-1)*end_rate);
endfunction

function value = event_component(monitor, index, time, state)
  all_values = monitor(time, state);
  value = all_values(index);
endfunction

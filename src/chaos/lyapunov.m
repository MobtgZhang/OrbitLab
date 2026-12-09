function report = lyapunov(rhs, initial, offset, duration, interval, options)
  if (nargin < 6), options = struct(); endif
  validateattributes([duration,interval],{'numeric'},{'real','finite','positive'});
  gap = norm(offset);
  if (gap <= eps*max(1,norm(initial))), error('OrbitLab:InvalidOffset','Offset is too small'); endif
  options = defaults(options,struct('integrator','rk45','rtol',1e-10,'atol',1e-12));
  options.output_stride = 1000000;
  state = initial(:);
  perturbed = state+offset(:);
  dimension = numel(state);
  count = ceil(duration/interval);
  times = (1:count).'*duration/count;
  accumulated = zeros(count,1);
  increments = zeros(count,1);
  distances = zeros(count,1);
  pair_rhs = @(time,pair) [rhs(time,pair(1:dimension));rhs(time,pair(dimension+1:end))];
  total = 0;
  options.t_end = 0;
  for index = 1:count
    options.t_start = options.t_end;
    options.t_end = times(index);
    segment = propagate(pair_rhs,[state;perturbed],options);
    if (! strcmp(segment.status,'success')), error('OrbitLab:LyapunovPropagation','%s',segment.reason); endif
    state = segment.y(end,1:dimension).';
    separation = segment.y(end,dimension+1:end).'-state;
    distance = norm(separation);
    if (distance == 0), error('OrbitLab:LyapunovUnderflow','Perturbed trajectories coincide'); endif
    increments(index) = log(distance/gap);
    distances(index) = distance;
    total += increments(index);
    accumulated(index) = total/times(index);
    perturbed = state+gap*(separation/distance);
  endfor
  report = struct('t',times,'exponent',accumulated,'log_growth',cumsum(increments), ...
                  'segment_distance',distances,'initial_distance',gap,'renormalization_interval',duration/count);
endfunction

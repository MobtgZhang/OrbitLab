function result = simulate(system, options)
  if (nargin < 2), options = struct(); endif
  system = defaults(system, struct('name','','units','normalized','frame','inertial', ...
                    'epoch',[],'time_scale','model_time','params',struct(),'source',''));
  initial = pack_state(system.positions, system.velocities);
  bodies = rows(system.positions);
  params = system.params;
  accel = [];
  switch system.model
    case 'nbody'
      params = defaults(params, struct('softening',0,'method','direct','theta',0.5,'block_size',64));
      validateattributes(system.masses, {'numeric'}, {'vector','numel',bodies,'real','finite','nonnegative'});
      validateattributes(system.G, {'numeric'}, {'scalar','real','finite','positive'});
      validateattributes(params.softening, {'numeric'}, {'scalar','real','finite','nonnegative'});
      masses = system.masses(:);
      accel = @(flat) reshape(nbody_acceleration(reshape(flat,3,[]).', masses, system.G, params).', [], 1);
      rhs = @(time, state) [state(3*bodies+1:end); accel(state(1:3*bodies))];
    case 'cr3bp'
      validateattributes(params.mass_ratio, {'numeric'}, {'scalar','real','finite','>',0,'<=',0.5});
      rhs = @(time, state) cr3bp(time, state, params.mass_ratio);
    case 'twobody'
      validateattributes(params.gm, {'numeric'}, {'scalar','real','finite','positive'});
      accel = @(position) central_acceleration(position, params.gm);
      rhs = @(time, state) two_body(time, state, params.gm);
    case 'perturbed'
      validateattributes(params.gm, {'numeric'}, {'scalar','real','finite','positive'});
      rhs = @(time, state) perturbed_orbit(time, state, params);
    otherwise
      error('OrbitLab:UnknownModel', 'Unknown model: %s', system.model);
  endswitch
  if (! strcmp(system.model,'nbody') && bodies != 1)
    error('OrbitLab:InvalidState', 'Model %s accepts a single state', system.model);
  endif
  if (isfield(options, 'collision_radius'))
    validateattributes(options.collision_radius, {'numeric'}, {'scalar','real','finite','positive'});
    if (! strcmp(system.model, 'nbody') || isfield(options,'events'))
      error('OrbitLab:InvalidOptions', 'Collision radius requires nbody and no custom events');
    endif
    pairs = zeros(0,2);
    if (bodies>1), pairs = nchoosek(1:bodies, 2); endif
    options.events = @(time, state) pair_collision(state, bodies, pairs, options.collision_radius);
    if (any(options.events(0, initial) <= 0))
      error('OrbitLab:InvalidState', 'A pair starts at or inside the collision radius');
    endif
  endif
  result = propagate(rhs, initial, options, accel);
  times = numel(result.t);
  result.q = permute(reshape(result.y(:,1:3*bodies).', 3,bodies,times), [3,2,1]);
  result.v = permute(reshape(result.y(:,3*bodies+1:end).', 3,bodies,times), [3,2,1]);
  result.time = result.t;
  result.positions = permute(result.q,[2,3,1]);
  result.velocities = permute(result.v,[2,3,1]);
  if (isfield(options, 'collision_radius') && ! isempty(result.events))
    for index = 1:numel(result.events)
      result.events(index).kind = 'collision';
      result.events(index).bodies = pairs(result.events(index).index,:);
    endfor
  endif
  system.params = params;
  result.metadata = struct('system',system,'options',options);
  result.invariants = invariants(result);
endfunction

function [values, terminal, sense] = pair_collision(state, bodies, pairs, radius)
  position = reshape(state(1:3*bodies), 3, []).';
  separation = position(pairs(:,1),:) - position(pairs(:,2),:);
  values = sqrt(sum(separation.^2,2)) - radius;
  terminal = true(size(values));
  sense = -ones(size(values));
endfunction

function [atlas, returns] = chaos_studies(config)
  for size_value = [config.grid,config.zoom_grid]
    validateattributes(size_value,{'numeric'},{'real','finite','integer','>=',3});
  endfor
  validateattributes(config.section_horizon,{'numeric'},{'real','finite','scalar','positive'});
  mass = jpl_periodic_orbits().mass_ratio;
  options = struct('mass_ratio',mass,'jacobi',3.05,'t_end',config.horizon,'dt',config.dt, ...
                   'collision_radii',[0.025,0.015],'escape_radius',2);
  atlas = escape_study(config,options);
  returns = return_study(config.section_horizon,options);
endfunction

function study = escape_study(config,options)
  overview = escape_basin(linspace(0.35,1.21,config.grid),linspace(-0.62,0.62,config.grid),options);
  x = linspace(0.91,1.035,config.zoom_grid);
  vx = linspace(-0.32,0.32,config.zoom_grid);
  zoom = escape_basin(x,vx,options);
  options.dt = zoom.step/2;
  refined = escape_basin(x,vx,options);
  both = zoom.class<=4 & refined.class<=4;
  same = zoom.class==refined.class;
  anchors = unique([1:4:numel(x),numel(x)]);
  [~,nearest] = min(abs((1:numel(x)).'-anchors),[],2);
  coarse = refined.class(anchors,anchors);
  reconstructed = coarse(nearest,nearest);
  comparable = refined.class<=4;
  spatial = comparable & reconstructed!=refined.class;
  late = refined.class>=1 & refined.class<=4 & refined.time>config.horizon/2;
  offsets = 2.^(0:floor(log2(max(1,(numel(x)-1)/4))));
  measured = zeros(numel(offsets),2);
  for index = 1:numel(offsets)
    gap = offsets(index);
    left = refined.class(:,1:end-gap);
    right = refined.class(:,1+gap:end);
    allowed = left<=4 & right<=4;
    measured(index,:) = [nnz(allowed & left!=right),nnz(allowed)];
  endfor
  trajectories = witness_orbits(refined,both & same);
  study = struct('overview',overview,'zoom',zoom,'refined',refined,'reconstructed',reconstructed, ...
                 'step_match',sum(same(both))/nnz(both), ...
                 'resolution_match',1-nnz(spatial)/nnz(comparable), ...
                 'step_change',both & !same,'spatial_change',spatial,'late',late, ...
                 'separations',offsets.'*(x(2)-x(1)),'neighbor_counts',measured,'witness',trajectories);
endfunction

function study = return_study(horizon,options)
  seeds = [linspace(0.864,0.938,13).',zeros(13,1); ...
           0.790,0; 0.807,0.04; 0.835,0; 0.851,0.07; 0.945,0.03; 1.033,-0.19];
  [starts,allowed] = cr3bp_section_state(seeds(:,1),seeds(:,2),options.mass_ratio,options.jacobi);
  assert(all(allowed));
  tracks = cell(rows(seeds),1);
  sections = tracks;
  crossings = zeros(0,6);
  owner = zeros(0,1);
  residual = zeros(0,1);
  for index = 1:rows(seeds)
    [section,track] = flight(starts(:,index),options,horizon,0.08,3e-9);
    sections{index} = section;
    tracks{index} = track;
    crossings = [crossings;section.states];
    owner = [owner;index*ones(rows(section.states),1)];
    residual = [residual;abs(jacobi_value(section.states,options.mass_ratio)-options.jacobi)];
  endfor
  study = struct('seeds',seeds,'crossings',crossings,'owner',owner,'jacobi_residual',residual, ...
                 'tracks',{tracks},'sections',{sections},'highlight',8,'horizon',horizon);
endfunction

function witness = witness_orbits(atlas,match)
  witness = [];
  left = atlas.class(:,1:end-1);
  right = atlas.class(:,2:end);
  collision_escape = ((left==2 & right>=3 & right<=4) | (right==2 & left>=3 & left<=4));
  checked = match(:,1:end-1) & match(:,2:end) & collision_escape;
  [rv,cx] = find(checked);
  first = sub2ind(size(atlas.class),rv,cx);
  second = sub2ind(size(atlas.class),rv,cx+1);
  score = min(atlas.time(first),atlas.time(second));
  [~,order] = sort(score,'descend');
  options = atlas.config;
  for index = order(1:min(12,numel(order))).'
    x = atlas.x(cx(index)+(0:1));
    vx = atlas.vx(rv(index));
    starts = cr3bp_section_state(x,vx*[1,1],options.mass_ratio,options.jacobi);
    [~,a] = flight(starts(:,1),options,options.t_end,0.035,1e-10);
    [~,b] = flight(starts(:,2),options,options.t_end,0.035,1e-10);
    codes = [event_code(a),event_code(b)];
    if (! isequal(codes,atlas.class([first(index),second(index)]))), continue; endif
    [~,a_refined] = flight(starts(:,1),options,options.t_end,0.0175,1e-12);
    [~,b_refined] = flight(starts(:,2),options,options.t_end,0.0175,1e-12);
    if (! isequal(codes,[event_code(a_refined),event_code(b_refined)])), continue; endif
    common = linspace(0,min(a_refined.t(end),b_refined.t(end)),401).';
    gap = vecnorm(interp1(a_refined.t,a_refined.y(:,1:2),common,'spline') ...
                  -interp1(b_refined.t,b_refined.y(:,1:2),common,'spline'),2,2);
    witness = struct('x',x,'vx',vx,'class',codes,'tracks',{{a_refined,b_refined}}, ...
                     'time',common,'distance',gap, ...
                     'time_refinement',abs([a.t(end)-a_refined.t(end),b.t(end)-b_refined.t(end)]));
    break;
  endfor
endfunction

function [section,run] = flight(initial,options,horizon,max_step,tolerance)
  rhs = @(time,state) cr3bp(time,state,options.mass_ratio);
  monitor = @(time,state) boundaries(state,options);
  propagation = struct('t_end',horizon,'max_step',max_step,'rtol',tolerance,'atol',tolerance/100, ...
                       'events',monitor);
  [section,run] = poincare_section(rhs,initial,propagation,2,0,1);
  if (strcmp(run.status,'failed')), error('OrbitLab:ChaosPropagation','%s',run.reason); endif
  ascending = section.states(:,5)>0;
  section.t = section.t(ascending);
  section.states = section.states(ascending,:);
endfunction

function [value,terminal,direction] = boundaries(state,options)
  mass = options.mass_ratio;
  value = [hypot(state(1)+mass,state(2))-options.collision_radii(1); ...
           hypot(state(1)-1+mass,state(2))-options.collision_radii(2); ...
           hypot(state(1),state(2))-options.escape_radius];
  terminal = true(3,1);
  direction = [-1;-1;1];
endfunction

function code = event_code(run)
  code = 0;
  if (strcmp(run.status,'terminated'))
    code = run.events(end).index-1;
    if (code==3 && run.y(end,1)>=0), code = 4; endif
  endif
endfunction

function value = jacobi_value(state,mass)
  value = sum(state(:,1:2).^2,2)+2*(1-mass)./hypot(state(:,1)+mass,state(:,2)) ...
          +2*mass./hypot(state(:,1)-1+mass,state(:,2))-sum(state(:,4:6).^2,2);
endfunction

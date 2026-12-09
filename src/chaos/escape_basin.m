function atlas = escape_basin(start_x, start_vx, config)
  config = defaults(config,struct('renormalization_interval',0.125));
  validateattributes(start_x,{'numeric'},{'real','finite','vector','nonempty'});
  validateattributes(start_vx,{'numeric'},{'real','finite','vector','nonempty'});
  validateattributes([config.t_end,config.dt,config.escape_radius,config.renormalization_interval], ...
                     {'numeric'},{'real','finite','positive'});
  validateattributes(config.collision_radii,{'numeric'},{'real','finite','numel',2,'positive'});
  [grid_x, grid_vx] = meshgrid(start_x,start_vx);
  mass = config.mass_ratio;
  [section,allowed] = cr3bp_section_state(grid_x,grid_vx,mass,config.jacobi);
  state = section([1,2,4,5],:);
  count = columns(state);
  flags = zeros(1,count);
  elapsed = config.t_end*ones(1,count);
  flags(!allowed) = 5;
  elapsed(!allowed) = NaN;
  indexes = find(allowed);
  perturbed = state;
  offset = 1e-7;
  perturbed(3,:) += offset;
  log_growth = zeros(1,count);
  ftle = NaN(1,count);
  residual = NaN(1,count);
  blocks = ceil(config.t_end/config.renormalization_interval);
  requested_steps = config.t_end/(blocks*config.dt);
  block_steps = max(1,ceil(requested_steps-4*eps(requested_steps)));
  steps = blocks*block_steps;
  step = config.t_end/steps;
  rhs = @(values) planar_rhs(values,mass,config.collision_radii);
  for index = 0:steps
    if (isempty(indexes)), break; endif
    current = state(:,indexes);
    first_distance = hypot(current(1,:)+mass,current(2,:));
    second_distance = hypot(current(1,:)-1+mass,current(2,:));
    first = first_distance <= config.collision_radii(1);
    second = second_distance <= config.collision_radii(2);
    outbound = hypot(current(1,:),current(2,:)) >= config.escape_radius & ...
               sum(current(1:2,:).*current(3:4,:),1) > 0;
    codes = 3*(outbound & current(1,:)<0) + 4*(outbound & current(1,:)>=0);
    codes(first) = 1; codes(second) = 2;
    codes(!all(isfinite(current),1)) = 6;
    done = codes>0;
    flags(indexes(done)) = codes(done);
    elapsed(indexes(done)) = step*index;
    elapsed(indexes(codes==6)) = NaN;
    current = current(:,!done);
    indexes = indexes(!done);
    if (isempty(indexes)), break; endif
    value = sum(current(1:2,:).^2,1)+2*(1-mass)./first_distance(!done)+2*mass./second_distance(!done) ...
            -sum(current(3:4,:).^2,1);
    residual(indexes) = max(residual(indexes),abs(value-config.jacobi));
    if (index>0 && mod(index,block_steps)==0)
      separation = perturbed(:,indexes)-current;
      distance = sqrt(sum(separation.^2,1));
      distance(distance<=eps) = NaN;
      log_growth(indexes) += log(distance/offset);
      perturbed(:,indexes) = current+separation.*(offset./distance);
    endif
    if (index == steps)
      ftle(indexes) = log_growth(indexes)/config.t_end;
      break;
    endif
    state(:,indexes) = rk_step(rhs,current,step);
    perturbed(:,indexes) = rk_step(rhs,perturbed(:,indexes),step);
  endfor
  atlas = struct('x',start_x,'vx',start_vx,'class',reshape(flags,size(grid_x)), ...
                 'time',reshape(elapsed,size(grid_x)),'ftle',reshape(ftle,size(grid_x)), ...
                 'jacobi_residual',reshape(residual,size(grid_x)),'step',step, ...
                 'renormalization_interval',config.t_end/blocks,'config',config, ...
                 'labels',{{'Undetermined','Primary 1 collision','Primary 2 collision', ...
                            'Escape at negative x','Escape at positive x','No section state','Numerical failure'}});
endfunction

function next = rk_step(rhs,current,step)
  first = rhs(current);
  second = rhs(current+step/2*first);
  third = rhs(current+step/2*second);
  fourth = rhs(current+step*third);
  next = current + step/6*(first+2*second+2*third+fourth);
endfunction

function rate = planar_rhs(state,mass,radii)
  x = state(1,:); y = state(2,:); vx = state(3,:); vy = state(4,:);
  first_x = x+mass; second_x = x-1+mass;
  first = (1-mass)./max(hypot(first_x,y),radii(1)/2).^3;
  second = mass./max(hypot(second_x,y),radii(2)/2).^3;
  rate = [vx;vy;x+2*vy-first.*first_x-second.*second_x;y-2*vx-(first+second).*y];
endfunction

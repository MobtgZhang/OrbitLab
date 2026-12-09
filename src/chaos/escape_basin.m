function atlas = escape_basin(start_x, start_vx, config)
  [grid_x, grid_vx] = meshgrid(start_x,start_vx);
  mass = config.mass_ratio;
  x = grid_x(:).';
  vx = grid_vx(:).';
  jacobi = config.jacobi;
  vy2 = x.^2+2*(1-mass)./abs(x+mass)+2*mass./abs(x-1+mass)-jacobi-vx.^2;
  state = [x;zeros(size(x));vx;sqrt(max(0,vy2))];
  count = numel(x);
  flags = zeros(1,count);
  elapsed = config.t_end*ones(1,count);
  invalid = vy2<0 | ! isfinite(vy2);
  flags(invalid) = 5;
  elapsed(invalid) = NaN;
  indexes = find(! invalid);
  perturbed = state;
  offset = 1e-7;
  perturbed(3,:) += offset;
  log_growth = zeros(1,count);
  ftle = NaN(1,count);
  steps = ceil(config.t_end/config.dt);
  step = config.t_end/steps;
  rhs = @(values) planar_rhs(values,mass,config.collision_radii);
  for index = 0:steps
    if (isempty(indexes)), break; endif
    current = state(:,indexes);
    first = hypot(current(1,:)+mass,current(2,:)) <= config.collision_radii(1);
    second = hypot(current(1,:)-1+mass,current(2,:)) <= config.collision_radii(2);
    outbound = hypot(current(1,:),current(2,:)) >= config.escape_radius & ...
               sum(current(1:2,:).*current(3:4,:),1) > 0;
    codes = 3*(outbound & current(1,:)<0) + 4*(outbound & current(1,:)>=0);
    codes(first) = 1; codes(second) = 2;
    done = codes>0;
    flags(indexes(done)) = codes(done);
    elapsed(indexes(done)) = step*index;
    current = current(:,!done);
    indexes = indexes(!done);
    if (isempty(indexes)), break; endif
    if (index>0 && (mod(index,20)==0 || index==steps))
      separation = perturbed(:,indexes)-current;
      distance = max(realmin,sqrt(sum(separation.^2,1)));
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
                 'time',reshape(elapsed,size(grid_x)),'ftle',reshape(ftle,size(grid_x)),'config',config, ...
                 'labels',{{'Undetermined','Primary 1 collision','Primary 2 collision', ...
                            'Escape at negative x','Escape at positive x','Forbidden'}});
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

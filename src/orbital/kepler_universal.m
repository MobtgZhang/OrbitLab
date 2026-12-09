function [position, velocity] = kepler_universal(initial_position, initial_velocity, elapsed, gm)
  validateattributes(gm, {'numeric'},{'scalar','real','finite','positive'});
  validateattributes(elapsed, {'numeric'},{'real','finite','vector'});
  pack_state(initial_position(:).',initial_velocity(:).');
  start = initial_position(:);
  speed = initial_velocity(:);
  radius = norm(start);
  if (radius == 0), error('OrbitLab:Singularity','Kepler initial radius is zero'); endif
  root_gm = sqrt(gm);
  alpha = 2/radius-dot(speed,speed)/gm;
  radial = dot(start,speed)/root_gm;
  position = zeros(numel(elapsed),3);
  velocity = position;
  for index = 1:numel(elapsed)
    time = elapsed(index);
    if (time == 0)
      position(index,:) = start.';
      velocity(index,:) = speed.';
      continue;
    endif
    direction = sign(time);
    target = root_gm*time;
    equation = @(chi) universal_time(chi,alpha,radius,radial)-target;
    upper = max(1e-12,abs(target)/radius);
    if (alpha > 0), upper = min(upper,abs(target)*alpha + 2*pi/sqrt(alpha)); endif
    if (alpha < 0), upper = min(upper, 1/sqrt(-alpha)); endif
    while (direction*equation(direction*upper) < 0), upper *= 2; endwhile
    chi = fzero(equation,sort([0,direction*upper]));
    [cosine,sine] = stumpff(alpha*chi^2);
    end_position = (1-chi^2*cosine/radius)*start + (time-chi^3*sine/root_gm)*speed;
    end_radius = norm(end_position);
    fdot = root_gm/(end_radius*radius)*(alpha*chi^3*sine-chi);
    gdot = 1-chi^2*cosine/end_radius;
    position(index,:) = end_position.';
    velocity(index,:) = (fdot*start+gdot*speed).';
  endfor
endfunction

function value = universal_time(chi,alpha,radius,radial)
  [cosine,sine] = stumpff(alpha*chi^2);
  value = radial*chi^2*cosine + (1-alpha*radius)*chi^3*sine + radius*chi;
endfunction

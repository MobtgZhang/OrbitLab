function transfer = lambert_solver(start, finish, duration, gm, options)
  if (nargin < 5), options = struct(); endif
  options = defaults(options, struct('path','short','revolutions',0,'branch','lower_z', ...
                                      'direction','','normal',[0;0;1],'verify',true));
  pack_state(start(:).',finish(:).');
  validateattributes(duration,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(gm,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(options.revolutions,{'numeric'},{'scalar','real','finite','nonnegative','integer'});
  start = start(:); finish = finish(:);
  start_radius = norm(start); end_radius = norm(finish);
  cross_product = cross(start,finish);
  angle = atan2(norm(cross_product),dot(start,finish));
  if (start_radius == 0 || end_radius == 0 || min(angle,pi-angle) < 1e-8)
    error('OrbitLab:DegenerateLambert','Lambert endpoints must define a noncollinear transfer plane');
  endif
  path = options.path;
  if (! any(strcmp(path,{'short','long'})) || ! any(strcmp(options.branch,{'lower_z','upper_z'})))
    error('OrbitLab:InvalidTransfer','Unknown Lambert path or branch');
  endif
  if (! isempty(options.direction))
    direction = find(strcmp(options.direction,{'prograde','retrograde'}),1);
    projection = dot(cross_product,options.normal(:));
    if (isempty(direction) || abs(projection) <= 1e-12*norm(cross_product)*norm(options.normal))
      error('OrbitLab:InvalidTransfer','Direction requires a meaningful reference normal');
    endif
    names = {'short','long'};
    path = names{1+(sign(projection) != 3-2*direction)};
  endif
  if (strcmp(path,'long')), angle = 2*pi-angle; endif
  geometry = sqrt(2*start_radius*end_radius)*cos(angle/2);
  params = [start_radius+end_radius, geometry, sqrt(gm)];
  travel = @(parameter) lambert_time(parameter, params);
  equation = @(parameter) travel(parameter)-duration;
  revolutions = options.revolutions;
  if (revolutions == 0)
    upper = (2*pi)^2-1e-5;
    if (equation(0) > 0)
      lower = -1;
      while (equation(lower) > 0 && lower > -1e5), lower *= 2; endwhile
      if (equation(lower)>0), error('OrbitLab:InfeasibleLambert','Flight time is below numerical range'); endif
    else
      lower = 0;
    endif
  else
    lower = (2*pi*revolutions)^2 + 1e-4;
    upper = (2*pi*(revolutions+1))^2 - 1e-4;
    turn = fminbnd(travel, lower, upper, optimset('TolX',1e-10));
    if (equation(turn) > 0)
      error('OrbitLab:InfeasibleLambert','Flight time is below the minimum of the requested branch');
    endif
    if (strcmp(options.branch,'lower_z')), upper = turn; else, lower = turn; endif
  endif
  if (! isfinite(equation(lower)) || ! isfinite(equation(upper)) || ...
      sign(equation(lower))*sign(equation(upper))>0)
    error('OrbitLab:InfeasibleLambert','Could not bracket the requested time of flight');
  endif
  parameter = fzero(equation,[lower,upper]);
  [actual_time, height] = lambert_time(parameter,params);
  f = 1-height/start_radius;
  g = geometry*sqrt(height/gm);
  gdot = 1-height/end_radius;
  initial_velocity = (finish - f*start)/g;
  final_velocity = (gdot*finish - start)/g;
  endpoint_error = [];
  if (options.verify)
    obtained = kepler_universal(start,initial_velocity,duration,gm);
    endpoint_error = norm(obtained-finish.')/end_radius;
    if (! isfinite(endpoint_error) || endpoint_error > 1e-7)
      error('OrbitLab:LambertResidual','Relative endpoint error %.4g exceeds 1e-7',endpoint_error);
    endif
  endif
  transfer = struct('initial_velocity',initial_velocity.','final_velocity',final_velocity.', ...
                    'angle',angle,'path',path,'branch',options.branch,'revolutions',revolutions, ...
                    'time_residual',actual_time-duration,'endpoint_error',endpoint_error, ...
                    'parameter',parameter,'status','success');
endfunction

function [time, height] = lambert_time(parameter, params)
  [cosine, sine] = stumpff(parameter);
  if (parameter < 0)
    quotient = -sqrt(2)*cosh(sqrt(-parameter)/2);
  elseif (parameter == 0)
    quotient = -sqrt(2);
  else
    quotient = -sin(sqrt(parameter)) /(sqrt(parameter)*sqrt(cosine));
  endif
  height = params(1) + params(2)*quotient;
  time = 0;
  if (height > 0)
    time = ((height/cosine)^(3/2)*sine + params(2)*sqrt(height))/params(3);
  endif
endfunction

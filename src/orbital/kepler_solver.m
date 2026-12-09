function [anomaly, residual] = kepler_solver(mean_anomaly, eccentricity)
  validateattributes(eccentricity, {'numeric'}, {'scalar','real','finite','nonnegative'});
  validateattributes(mean_anomaly, {'numeric'}, {'real','finite'});
  e = eccentricity;
  anomaly = zeros(size(mean_anomaly));
  residual = anomaly;
  for index = 1:numel(mean_anomaly)
    mean_value = mean_anomaly(index);
    if (e == 0)
      anomaly(index) = mean_value;
    elseif (e < 1)
      centered = rem(mean_value,2*pi);
      if (centered > pi), centered -= 2*pi; endif
      if (centered < -pi), centered += 2*pi; endif
      target = abs(centered);
      magnitude = target;
      if (target > 0 && target < pi)
        magnitude = elliptic_root(target,e);
      endif
      root = sign(centered)*magnitude;
      anomaly(index) = root+(mean_value-centered);
      residual(index) = elliptic_mean(root,e)-centered;
    elseif (e == 1)
      root = 2*sinh(asinh(1.5*mean_value)/3);
      anomaly(index) = root;
      residual(index) = root+root^3/3-mean_value;
    elseif (mean_value != 0)
      target = abs(mean_value);
      equation = @(value) e*sinh(value)-value-target;
      root = fzero(equation, [0, asinh(target/e)+2]);
      anomaly(index) = sign(mean_value)*root;
      residual(index) = sign(mean_value)*equation(root);
    endif
  endfor
endfunction

function root = elliptic_root(target,e)
  % Scale the bracket to keep tiny roots resolvable.
  linear_bound = target/(1-e);
  cubic_bound = nthroot(1.5*pi^2*(target/e),3);
  scale = min([pi,2*linear_bound,2*cubic_bound]);
  lower = 0;
  upper = 1;
  fraction = 0.5;
  for iteration = 1:64
    root = scale*fraction;
    relative = elliptic_mean(root,e)/target-1;
    if (abs(relative) <= 4*eps), return; endif
    if (relative < 0), lower = fraction; else, upper = fraction; endif
    derivative = (scale/target)*((1-e)+2*e*sin(root/2)^2);
    candidate = fraction-relative/derivative;
    if (candidate <= lower || candidate >= upper), candidate = (lower+upper)/2; endif
    if (candidate == fraction), return; endif
    fraction = candidate;
  endfor
endfunction

function mean_value = elliptic_mean(anomaly,e)
  if (abs(anomaly) < 0.5)
    % Evaluate E - sin(E) without cancellation.
    square = anomaly^2;
    tail = 1/39916800-square*(1/6227020800-square*(1/1307674368000-square/355687428096000));
    difference = anomaly^3*(1/6-square*(1/120-square*(1/5040-square*(1/362880-square*tail))));
    mean_value = (1-e)*anomaly + e*difference;
  else
    mean_value = anomaly-e*sin(anomaly);
  endif
endfunction

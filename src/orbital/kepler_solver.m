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
      wrapped = rem(mean_value,2*pi);
      centered = mod(wrapped+pi,2*pi)-pi;
      if (centered == 0), root = 0;
      else, root = fzero(@(value) value-e*sin(value)-centered, centered+[-e,e]); endif
      anomaly(index) = root+(mean_value-centered);
      residual(index) = root-e*sin(root)-centered;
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

function [rate, jacobian, potential] = cr3bp(~, state, mass_ratio)
  position = state(1:3);
  velocity = state(4:6);
  if (nargout > 1)
    [potential, gradient, hessian] = cr3bp_potential(position, mass_ratio);
  else
    [~, gradient] = cr3bp_potential(position, mass_ratio);
  endif
  coriolis = [0,2,0;-2,0,0;0,0,0];
  rate = [velocity; gradient + coriolis*velocity];
  if (nargout > 1), jacobian = [zeros(3), eye(3); hessian, coriolis]; endif
endfunction

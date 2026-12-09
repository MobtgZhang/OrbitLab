function [position, velocity] = elements_to_state(elements, gm)
  e = elements.e;
  if (isfield(elements,'p')), p = elements.p; else, p = elements.a*(1-e^2); endif
  validateattributes(gm, {'numeric'}, {'scalar','real','finite','positive'});
  validateattributes(p, {'numeric'}, {'scalar','real','finite','positive'});
  validateattributes(e, {'numeric'}, {'scalar','real','finite','nonnegative'});
  nu = elements.nu;
  if (1+e*cos(nu) <= 0 || (e >= 1 && abs(mod(nu+pi,2*pi)-pi) >= acos(-1/e)))
    error('OrbitLab:InvalidElements', 'True anomaly lies outside the physical conic branch');
  endif
  rotation = rotate_z(elements.raan) * rotate_x(elements.i) * rotate_z(elements.argp);
  position = (rotation * (p/(1+e*cos(nu))*[cos(nu);sin(nu);0])).';
  velocity = (rotation * (sqrt(gm/p)*[-sin(nu); e+cos(nu); 0])).';
endfunction

function rotation = rotate_z(angle)
  rotation = [cos(angle),-sin(angle),0;sin(angle),cos(angle),0;0,0,1];
endfunction

function rotation = rotate_x(angle)
  rotation = [1,0,0;0,cos(angle),-sin(angle);0,sin(angle),cos(angle)];
endfunction

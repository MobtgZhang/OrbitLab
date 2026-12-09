function [state, allowed] = cr3bp_section_state(x, vx, mass_ratio, jacobi)
  validateattributes(x,{'numeric'},{'real','finite','nonempty'});
  validateattributes(vx,{'numeric'},{'real','finite','size',size(x)});
  validateattributes(mass_ratio,{'numeric'},{'real','finite','scalar','>',0,'<=',0.5});
  validateattributes(jacobi,{'numeric'},{'real','finite','scalar'});
  x = x(:).';
  vx = vx(:).';
  vy2 = x.^2+2*(1-mass_ratio)./abs(x+mass_ratio)+2*mass_ratio./abs(x-1+mass_ratio)-jacobi-vx.^2;
  allowed = isfinite(vy2) & vy2>0;
  vy2(!allowed) = NaN;
  state = [x;zeros(size(x));zeros(size(x));vx;sqrt(vy2);zeros(size(x))];
endfunction

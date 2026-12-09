function ratio = mass_ratio_for_burn(delta_v, specific_impulse, standard_gravity)
  if (nargin < 3), standard_gravity = 9.80665; endif
  ratio = exp(delta_v./(specific_impulse.*standard_gravity));
endfunction

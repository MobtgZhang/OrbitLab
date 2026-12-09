function info = integrator_info(method)
  methods = {'euler','symplectic_euler','rk2','rk4','verlet','leapfrog','rk45','yoshida4'};
  orders = [1, 1, 2, 4, 2, 2, 5, 4];
  index = find(strcmp(lower(method), methods), 1);
  if (isempty(index)), error('OrbitLab:UnknownIntegrator', 'Unknown integrator: %s', method); endif
  split = ismember(index, [2, 5, 6, 8]);
  info = struct('name', methods{index}, 'order', orders(index), 'fixed_step', index != 7, ...
                'symplectic_split', split, 'supports_velocity_dependent_force', ! split);
endfunction

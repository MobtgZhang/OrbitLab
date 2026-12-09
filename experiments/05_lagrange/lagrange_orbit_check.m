function check = lagrange_orbit_check(orbit,catalog)
  jacobi = cr3bp_jacobi(orbit.states,orbit.mass_ratio);
  [~,ordering] = sort(abs(orbit.multipliers));
  pair = orbit.multipliers(ordering([1,end]));
  spin = [0,-1,0;1,0,0;0,0,0];
  coordinate_map = [eye(3),zeros(3);spin,eye(3)];
  form = coordinate_map.'*[zeros(3),eye(3);-eye(3),zeros(3)]*coordinate_map;
  matrix = orbit.monodromy;
  check = struct('jacobi',jacobi,'jacobi_drift',max(abs(jacobi-jacobi(1))), ...
                 'radius',abs(pair(2)),'growth_rate',log(abs(pair(2)))/orbit.period, ...
                 'reciprocal_defect',abs(prod(pair)-1), ...
                 'symplectic_defect',norm(matrix.'*form*matrix-form,Inf), ...
                 'flow_defect',norm(matrix*cr3bp(0,orbit.initial,orbit.mass_ratio)- ...
                                     cr3bp(0,orbit.initial,orbit.mass_ratio),Inf));
  if (nargin>1)
    check.stability_index = abs(sum(pair))/2;
    check.catalog_index_error = abs(check.stability_index-catalog.stability(end));
    check.catalog_jacobi_error = abs(jacobi(1)-catalog.jacobi(end));
    check.catalog_period_error = abs(orbit.period-catalog.period(end));
    check.catalog_state_error = norm(orbit.initial-catalog.states(end,:).',Inf);
    check.stm_check = stm_difference(orbit);
  endif
endfunction

function comparison = stm_difference(orbit)
  row = 76;
  duration = orbit.t(row);
  direction = [1;-2;3;1;-1;2]/sqrt(20);
  stm = reshape(orbit.stm(row,:),6,6);
  exact = stm*direction;
  rhs = @(time,state) cr3bp(time,state,orbit.mass_ratio);
  options = odeset('RelTol',2e-13,'AbsTol',2e-14);
  [~,nominal] = ode45(rhs,[0,duration],orbit.initial,options);
  increments = logspace(-3,-8,6).';
  central = zeros(size(increments));
  forward = central;
  for index = 1:numel(increments)
    step = increments(index);
    [~,plus] = ode45(rhs,[0,duration],orbit.initial+step*direction,options);
    [~,minus] = ode45(rhs,[0,duration],orbit.initial-step*direction,options);
    central(index) = norm((plus(end,:)-minus(end,:)).'/(2*step)-exact,Inf);
    forward(index) = norm((plus(end,:)-nominal(end,:)).'/step-exact,Inf);
  endfor
  comparison = struct('duration',duration,'direction',direction,'increment',increments, ...
                      'central_error',central,'forward_error',forward);
endfunction

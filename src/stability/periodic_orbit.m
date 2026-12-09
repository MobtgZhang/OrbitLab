function orbit = periodic_orbit(seed, period, mass_ratio, family)
  initial = seed(:);
  initial([2,4,6]) = 0;
  half_period = period/2;
  switch family
    case 'halo'
      free = [1,5];
      constraint = [2,4,6];
    case 'lyapunov'
      initial(3) = 0;
      free = 5;
      constraint = [2,4];
    otherwise
      error('OrbitLab:UnknownFamily','Unknown periodic orbit family: %s',family);
  endswitch
  options = odeset('RelTol',2e-12,'AbsTol',2e-13);
  rhs = @(time,state) cr3bp_variational(time,state,mass_ratio);
  for iteration = 1:16
    [~, samples] = ode45(rhs,[0,half_period],[initial;eye(6)(:)],options);
    finish = samples(end,:).';
    defect = finish(constraint);
    if (norm(defect,Inf)<3e-12), break; endif
    flow = cr3bp(half_period,finish(1:6),mass_ratio);
    stm = reshape(finish(7:end),6,6);
    change = [stm(constraint,free),flow(constraint)]\defect;
    initial(free) -= change(1:end-1);
    half_period -= change(end);
    if (! isfinite(half_period) || half_period <= 0)
      error('OrbitLab:CorrectionFailed','Half-period became invalid');
    endif
  endfor
  if (norm(defect,Inf)>=3e-12 || half_period < period/5 || abs(initial(5)) < 1e-6)
    error('OrbitLab:CorrectionFailed','Periodic shooting did not converge to a nontrivial orbit');
  endif
  period = 2*half_period;
  [times, samples] = ode45(rhs,linspace(0,period,301),[initial;eye(6)(:)],options);
  monodromy = reshape(samples(end,7:end),6,6);
  closure = norm(samples(end,1:6).'-initial);
  if (closure > 1e-7), error('OrbitLab:CorrectionFailed','Full-period closure is %.4g',closure); endif
  orbit = struct('family',family,'initial',initial,'period',period,'t',times, ...
                 'states',samples(:,1:6),'stm',samples(:,7:end),'monodromy',monodromy, ...
                 'multipliers',eig(monodromy),'closure',closure,'half_residual',norm(defect), ...
                 'iterations',iteration,'mass_ratio',mass_ratio);
endfunction

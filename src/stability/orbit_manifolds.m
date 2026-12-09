function branches = orbit_manifolds(orbit, phases, displacement, duration)
  [directions, values] = eig(orbit.monodromy);
  multipliers = diag(values);
  [~, stable] = min(abs(multipliers));
  [~, unstable] = max(abs(multipliers));
  if (abs(multipliers(unstable))<1+1e-5 || max(abs(imag(multipliers([stable,unstable]))))>1e-7)
    error('OrbitLab:NoHyperbolicDirection','Expected a real hyperbolic eigenpair');
  endif
  rhs = @(time,state) cr3bp(time,state,orbit.mass_ratio);
  options = odeset('RelTol',1e-10,'AbsTol',1e-12);
  branches = struct('phase',{},'direction',{},'side',{},'t',{},'state',{});
  names = {'stable','unstable'};
  for phase = phases(:).'
    stm = reshape(orbit.stm(phase,:),6,6);
    for kind = 1:2
      indexes = [stable,unstable];
      direction = real(stm*directions(:,indexes(kind)));
      direction /= norm(direction);
      for side = [-1,1]
        initial = orbit.states(phase,:).' + side*displacement*direction;
        [times,states] = ode45(rhs,linspace(0,(2*kind-3)*duration,180),initial,options);
        branches(end+1) = struct('phase',orbit.t(phase)/orbit.period,'direction',names{kind}, ...
                                 'side',side,'t',times,'state',states);
      endfor
    endfor
  endfor
endfunction

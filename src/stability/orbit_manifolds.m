function branches = orbit_manifolds(orbit, phases, displacement, duration, gates)
  if (nargin<5), gates = []; endif
  validateattributes(displacement,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(duration,{'numeric'},{'scalar','real','finite','positive'});
  if (! isempty(gates))
    validateattributes(gates,{'numeric'},{'vector','numel',2,'real','finite','increasing'});
    gates = gates(:);
  endif
  [directions, values] = eig(orbit.monodromy);
  multipliers = diag(values);
  [~, stable] = min(abs(multipliers));
  [~, unstable] = max(abs(multipliers));
  if (abs(multipliers(unstable))<1+1e-5 || abs(multipliers(stable))>1-1e-5 || ...
      max(abs(imag(multipliers([stable,unstable]))))>1e-7)
    error('OrbitLab:NoHyperbolicDirection','Expected a real hyperbolic eigenpair');
  endif
  rhs = @(time,state) cr3bp(time,state,orbit.mass_ratio);
  options = odeset('RelTol',1e-10,'AbsTol',1e-12);
  event = @(time,state) gate_event(time,state,gates);
  branches = struct('phase',{},'direction',{},'side',{},'t',{},'state',{}, ...
                    'gate',{},'gate_x',{},'section_state',{});
  names = {'stable','unstable'};
  indexes = [stable,unstable];
  for phase = phases(:).'
    stm = reshape(orbit.stm(phase,:),6,6);
    for kind = 1:2
      direction = real(stm*directions(:,indexes(kind)));
      direction /= norm(direction);
      for side = [-1,1]
        initial = orbit.states(phase,:).' + side*displacement*direction;
        end_time = (2*kind-3)*duration;
        gate = 0;
        gate_x = NaN;
        section = zeros(0,6);
        if (isempty(gates))
          [times,states] = ode45(rhs,linspace(0,end_time,180),initial,options);
        else
          if (initial(1)<=gates(1) || initial(1)>=gates(2))
            error('OrbitLab:InvalidManifoldGates','Seed lies outside the section gates');
          endif
          integration = propagate(rhs,initial,struct('t_end',end_time,'dt',0.01,'max_step',0.025, ...
                                    'rtol',1e-10,'atol',1e-12,'events',event));
          if (strcmp(integration.status,'failed'))
            error('OrbitLab:ManifoldPropagationFailed','%s',integration.reason);
          endif
          times = integration.t;
          states = integration.y;
          if (! isempty(integration.events))
            gate = integration.events(end).index;
            gate_x = gates(gate);
            section = integration.events(end).state.';
          endif
        endif
        branches(end+1) = struct('phase',orbit.t(phase)/orbit.period,'direction',names{kind}, ...
                                 'side',side,'t',times,'state',states,'gate',gate, ...
                                 'gate_x',gate_x,'section_state',section);
      endfor
    endfor
  endfor
endfunction

function [value,terminal,direction] = gate_event(~,state,gates)
  value = state(1)-gates;
  terminal = true(size(gates));
  direction = zeros(size(gates));
endfunction

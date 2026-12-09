function [data, metrics, views, motion] = lab_integrators(config)
  data = integrator_accuracy(config);
  legends = strrep(data.methods,'_',' ');
  times = cellfun(@(hist) hist.t/(2*pi),data.histories,'UniformOutput',false);
  energy = cellfun(@(hist) max(eps,hist.energy),data.histories,'UniformOutput',false);
  phase = cellfun(@(hist) hist.phase,data.histories,'UniformOutput',false);
  momentum = cellfun(@(hist) max(eps,hist.momentum),data.histories,'UniformOutput',false);
  views = {line_view('orders','Eccentric two-body convergence (e = 0.6)','Step size [TU]','Endpoint error [DU]',data.step,data.error,legends,'loglog'), ...
           line_view('energy','Circular two-body orbit: energy drift','Time [orbital periods]','Relative energy error',times,energy,legends,'semilogy'), ...
           line_view('phase','Circular two-body orbit: phase error','Time [orbital periods]','Unwrapped phase error [rad]',times,phase,legends), ...
           line_view('cost','Eccentric two-body cost and accuracy (e = 0.6)','Force evaluations','Endpoint error [DU]', ...
                     [num2cell(data.cost,1),{data.pareto(:,1)}], ...
                     [num2cell(data.error,1),{data.pareto(:,2)}],[legends,{'Pareto front'}],'loglog'), ...
           line_view('momentum','Circular two-body orbit: angular momentum drift','Time [orbital periods]', ...
                     'Relative angular momentum error',times,momentum,legends,'semilogy'), ...
           line_view('time_reversal','Fixed-time forward and reverse propagation','Integrator index','State mismatch [normalized]', ...
                     (1:numel(legends)).',max(data.reversibility(:),eps),{},'semilogy')};
  views{4}.reference_series = numel(legends)+1;
  views{6}.ticks = legends;
  stability = data.stability;
  views{end+1} = line_view('stability','Fixed-step stability on the unit-frequency oscillator', ...
                           'Step size × angular frequency','Spectral radius',stability.step, ...
                           [stability.spectral_radius,ones(size(stability.step))],[legends,{'Growth threshold'}],'semilogy');
  views{end}.reference_series = numel(legends)+1;
  periapsis = data.periapsis;
  position_error = cellfun(@(values) max(eps,values),periapsis.position_error,'UniformOutput',false);
  views{end+1} = line_view('periapsis','Two-body periapsis passage (e = 0.95)', ...
                           'Time from exact periapsis [TU]','Absolute position error [DU]', ...
                           periapsis.time,position_error,periapsis.methods,'semilogy');
  metrics = struct();
  for index = 1:numel(data.methods)
    metrics.([data.methods{index},'_order']) = data.orders(index);
    metrics.([data.methods{index},'_long_max_energy']) = max(data.histories{index}.energy);
    metrics.([data.methods{index},'_oscillator_step_limit']) = stability.last_step_before_growth(index);
  endfor
  metrics.periapsis_ode45_max_position_error = max(periapsis.position_error{end});
  common_time = linspace(0,min(2*pi*config.periods,8*pi),280).';
  tracks = {[cos(common_time),sin(common_time),zeros(size(common_time))]};
  chosen = [1,4,5,8];
  for index = chosen
    history = data.histories{index};
    tracks{end+1} = interp1(history.t,history.state(:,1:3),common_time);
  endfor
  track_labels = [{'Exact'},legends(chosen)];
  x = cellfun(@(track) track(:,1),tracks,'UniformOutput',false);
  y = cellfun(@(track) track(:,2),tracks,'UniformOutput',false);
  views{end+1} = line_view('orbital_drift','Circular two-body orbit: central inertial plane', ...
                           'x [DU]','y [DU]',x,y,track_labels,'orbit');
  motion = motion_view(common_time,tracks,track_labels,'Central inertial','DU');
endfunction

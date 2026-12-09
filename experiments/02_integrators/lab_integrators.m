function [data, metrics, views, motion] = lab_integrators(config)
  data = integrator_accuracy(config);
  names = {'Euler','Symplectic Euler','Midpoint RK2','RK4','Velocity Verlet', ...
           'Leapfrog','Dormand–Prince','Yoshida 4'};
  times = cellfun(@(history) history.t/(2*pi),data.histories,'UniformOutput',false);
  energy = cellfun(@(history) history.energy,data.histories,'UniformOutput',false);
  phase = cellfun(@(history) history.phase,data.histories,'UniformOutput',false);
  momentum = cellfun(@(history) history.momentum,data.histories,'UniformOutput',false);
  views = {convergence_view(data,names),cost_view(data,names),budget_view(data,names), ...
           method_view('energy','Energy along the circular benchmark','Elapsed reference periods', ...
                       '|ΔE| / |E₀|',times,log_values(energy),names,'semilogy',1:8), ...
           phase_view(times,phase,names), ...
           method_view('momentum','Angular momentum along the circular benchmark','Elapsed reference periods', ...
                       '|ΔLz| / |Lz₀|',times,log_values(momentum),names,'semilogy',1:8), ...
           method_view('time_reversal','Forward and backward across the same grid','Step size [TU]', ...
                       'Return mismatch ‖Δ(r,v)‖ in normalized units',data.step,max(eps,data.return_errors),names,'loglog',1:8), ...
           stability_view(data.stability,names),periapsis_view(data.periapsis,names)};
  [views{end+1},motion] = orbital_view(data,names);
  for index = 1:numel(views)
    views{index} = attach_key(views{index});
  endfor

  metrics = struct();
  for index = 1:numel(data.methods)
    method = data.methods{index};
    history = data.histories{index};
    metrics.([method,'_order']) = data.orders(index);
    metrics.([method,'_long_max_energy']) = max(history.energy);
    metrics.([method,'_long_max_momentum']) = max(history.momentum);
    metrics.([method,'_long_final_phase']) = history.phase(end);
    metrics.([method,'_long_force_calls']) = history.stats.force_calls;
    metrics.([method,'_oscillator_step_limit']) = data.stability.stability_limit(index);
  endfor
  metrics.periapsis_ode45_max_position_error = max(data.periapsis.position_error{end});
  metrics.periapsis_rk45_min_step = min(diff(data.periapsis.time{4}));
  metrics.periapsis_rk45_rejected_steps = data.periapsis.stats{4}.rejected_steps;
endfunction

function view = phase_view(times,phase,names)
  coarse = [1,2];
  fine = 3:8;
  left = method_view('','First-order methods','Elapsed reference periods','Phase error [rad]', ...
      times(coarse),phase(coarse),names(coarse),'line',coarse);
  right = method_view('','Higher-order methods','Elapsed reference periods','Phase error [rad]', ...
      times(fine),phase(fine),names(fine),'line',fine);
  view = two_panels('phase',left,right);
endfunction

function view = convergence_view(data,names)
  left = method_view('','Eccentric orbit, common fixed grid','Step size [TU]', ...
      'Endpoint position error [DU]',data.step,data.error,names,'loglog',1:8);
  left.y_ticks = 10.^(-15:2:-1);
  left.labels = {};
  center_step = sqrt(data.step(1:end-1).*data.step(2:end));
  guide_steps = repmat({[min(center_step);max(center_step)]},1,4);
  guide_orders = num2cell(repmat([1,2,4,5],2,1),1);
  labels = arrayfun(@(index) sprintf('%s  %0.2f',names{index},data.orders(index)),1:8,'UniformOutput',false);
  right = method_view('','Order measured between adjacent grids','Geometric mean step [TU]', ...
      'log₂(error at h / error at h/2)',[guide_steps,repmat({center_step},1,8)], ...
      [guide_orders,num2cell(data.local_orders,1)],[repmat({''},1,4),labels],'semilogx',[8*ones(1,4),1:8]);
  right.series_style(1:4) = repmat({{'LineStyle',':','LineWidth',0.9}},1,4);
  right.y_limits = [-1,5.5];
  right.y_ticks = [0,1,2,3,4,5];
  view = two_panels('orders',left,right);
endfunction

function view = cost_view(data,names)
  panels = cell(1,2);
  abscissa = {data.cost,1000*data.seconds};
  fronts = {data.pareto,[1000*data.time_pareto(:,1),data.time_pareto(:,2)]};
  labels = {'Force evaluations','Median elapsed time [ms]'};
  titles = {'Accuracy per force evaluation','Accuracy per elapsed time'};
  for panel = 1:2
    front = fronts{panel};
    panels{panel} = method_view('',titles{panel},labels{panel},'Position error [DU]', ...
        [num2cell(abscissa{panel},1),{front(:,1)}],[num2cell(data.error,1),{front(:,2)}], ...
        [names,{'Pareto front'}],'loglog',[1:8,1]);
    panels{panel}.reference_series = 9;
    panels{panel}.series_style{9} = {'LineWidth',1.1};
    panels{panel}.y_ticks = 10.^(-15:2:-1);
  endfor
  panels{1}.labels = {};
  view = two_panels('cost',panels{:});
endfunction

function view = budget_view(data,names)
  budgets = data.budgets;
  left = method_view('','Fewest force calls','Allowed endpoint error [DU]', ...
      'Force evaluations',budgets.limit,budgets.min_force_calls,{},'loglog',1:8);
  right = method_view('','Shortest measured time','Allowed endpoint error [DU]', ...
      'Median time [ms]',budgets.limit,1000*budgets.seconds,names,'loglog',1:8);
  left.x_ticks = budgets.limit(end:-1:1);
  right.x_ticks = left.x_ticks;
  view = two_panels('error_budget',left,right);
endfunction

function view = stability_view(study,names)
  growth = method_view('','Amplification per step','Normalized step hω','Spectral radius ρ(A)', ...
      study.step,[study.spectral_radius,ones(size(study.step))],[names,{'Neutral line'}],'semilogy',[1:8,1]);
  growth.reference_series = 9;
  growth.series_style{9} = {'LineWidth',1};
  growth.x_limits = [0,3];
  growth.y_limits = [0.78,4.5];
  growth.y_ticks = [0.8,1,1.5,2,3,4];
  growth.y_tick_labels = {'0.8','1','1.5','2','3','4'};

  curves = cell(1,3);
  step_sizes = [0.85,1.8,2.08];
  sample_counts = [128,128,4];
  rhs = @(time,state) [state(2);-state(1)];
  accel = @(position) -position;
  for index = 1:3
    path = zeros(sample_counts(index),2);
    path(1,:) = [0,0.08];
    for sample = 2:rows(path)
      path(sample,:) = integration_step('verlet',rhs,accel,0,path(sample-1,:).',step_sizes(index)).';
    endfor
    curves{index} = path;
  endfor
  x = cellfun(@(path) path(:,1),curves,'UniformOutput',false);
  y = cellfun(@(path) path(:,2),curves,'UniformOutput',false);
  portrait = method_view('','Verlet phase space across hω = 2','Position q','Scaled velocity v / ω', ...
      x,y,{'hω = 0.85','hω = 1.80','hω = 2.08'},'orbit',[4,1,5]);
  portrait.series_style = {{'LineStyle','none','Marker','o','MarkerSize',3.3}, ...
      {'LineStyle','none','Marker','x','MarkerSize',3.6},{'LineStyle','-','Marker','s','MarkerSize',5}};
  portrait.x_limits = [-0.54,0.75];
  portrait.y_limits = [-0.39,0.39];
  view = two_panels('stability',growth,portrait);
endfunction

function view = periapsis_view(study,names)
  focus_window = 0.48;
  selected = [1,2,3,4];
  colors = [4,5,8,7];
  labels = names(colors);
  x = {study.reference_track(:,1)};
  y = {study.reference_track(:,2)};
  for index = selected
    x{end+1} = study.position{index}(:,1);
    y{end+1} = study.position{index}(:,2);
  endfor
  x{end+1} = 0;
  y{end+1} = 0;
  orbit = method_view('','Accepted positions near periapsis','x [DU]','y [DU]',x,y, ...
                      [{'Exact path'},labels,{''}],'orbit',[1,colors,2]);
  orbit.series_style{1} = {'LineWidth',2.1};
  for index = 2:4
    orbit.series_style{index} = {'LineStyle','--','LineWidth',1.4,'Marker','o','MarkerSize',4.5};
  endfor
  orbit.series_style{5} = {'LineStyle','none','Marker','.','MarkerSize',2};
  orbit.series_style{6} = {'LineStyle','none','Marker','o','MarkerFaceColor','auto','MarkerSize',5};
  orbit.x_limits = [-0.86,0.16];
  orbit.y_limits = [-0.39,0.39];
  sample_steps = cellfun(@diff,study.time,'UniformOutput',false);
  centers = cellfun(@(time) (time(2:end)+time(1:end-1))/2,study.time,'UniformOutput',false);
  step_guide = study.passage_time;
  step = method_view('','Accepted steps','','Step size [TU]', ...
      {centers{1},centers{4},[-focus_window,focus_window]}, ...
      {sample_steps{1},sample_steps{4},[step_guide,step_guide]}, ...
      {'Fixed step','','Local timescale'},'semilogy',[4,7,1]);
  step.reference_series = 3;
  step.series_style{3} = {'LineWidth',0.9};
  step.x_limits = [-focus_window,focus_window];
  step.y_limits = [1e-4,0.3];
  step.title = 'Step size collapses at closest approach';
  error_plot = method_view('','Position error through the passage','Time from exact periapsis [TU]','Position error [DU]', ...
      study.time,log_values(study.position_error),[labels,{'Octave ode45'}],'semilogy',[colors,1]);
  error_plot.reference_series = 5;
  error_plot.series_style{5} = {'LineWidth',1.1};
  error_plot.labels(1:4) = {''};
  error_plot.x_limits = [-focus_window,focus_window];
  error_plot.y_ticks = 10.^(-14:3:1);
  view = struct('id','periapsis','panels',{{orbit,step,error_plot}}, ...
                'panel_positions',[0.083,0.222,0.414,0.675;0.61,0.645,0.355,0.252;0.61,0.222,0.355,0.288]);
endfunction

function [view,motion] = orbital_view(data,names)
  spatial = [1,3];
  phase_methods = [4,5,8];
  last_time = min(8*pi,data.histories{1}.t(end));
  time = linspace(0,last_time,401).';
  exact = [cos(time),sin(time),zeros(size(time))];
  tracks = {exact};
  for index = [spatial,phase_methods]
    history = data.histories{index};
    tracks{end+1} = interp1(history.t,history.state(:,1:3),time,'spline');
  endfor
  motion = motion_view(time,tracks,[{'Exact'},names([spatial,phase_methods])],'Central inertial','DU');
  displayed = tracks(1:3);
  x = cellfun(@(track) track(:,1),displayed,'UniformOutput',false);
  y = cellfun(@(track) track(:,2),displayed,'UniformOutput',false);
  endpoint_x = cellfun(@(track) track(end,1),displayed,'UniformOutput',false);
  endpoint_y = cellfun(@(track) track(end,2),displayed,'UniformOutput',false);
  shape = method_view('','Orbit shape at equal scale','x [DU]','y [DU]', ...
      [x,endpoint_x],[y,endpoint_y],[{'Exact'},names(spatial),{'','',''}], ...
      'orbit',[1,spatial,1,spatial]);
  shape.reference_series = [1,4];
  shape.series_style{1} = {'LineStyle','--','LineWidth',1.4};
  shape.series_style(4:6) = repmat({{'LineStyle','none','Marker','o','MarkerSize',5,'MarkerFaceColor','auto'}},1,3);
  offsets = cellfun(@(history) interp1(history.t,history.phase,time), ...
                    data.histories(phase_methods),'UniformOutput',false);
  zoom = method_view('','Phase over the same interval','Elapsed reference periods', ...
      'Unwrapped angle difference [mrad]',time/(2*pi),cellfun(@(phase) 1000*phase,offsets,'UniformOutput',false), ...
      names(phase_methods),'line',phase_methods);
  zoom.x_limits = [0,last_time/(2*pi)];
  view = two_panels('orbital_drift',shape,zoom);
endfunction

function specification = method_view(id,title_text,x_label,y_label,x,y,labels,kind,colors)
  specification = line_view(id,title_text,x_label,y_label,x,y,labels,kind);
  dash = {'-','--',':','-.','-','--','-','-.'};
  markers = {'o','s','^','d','v','>','+','x'};
  specification.color_indices = colors;
  specification.title_size = 7.5;
  specification.font_size = 5.7;
  specification.series_style = cell(size(colors));
  for index = 1:numel(colors)
    color = colors(index);
    specification.series_style{index} = {'LineStyle',dash{color},'LineWidth',1.9};
    if (numel(specification.x{index})<=8)
      specification.series_style{index} = [specification.series_style{index}, ...
                                           {'Marker',markers{color},'MarkerSize',4.3}];
    endif
  endfor
endfunction

function view = two_panels(id,left,right)
  view = struct('id',id,'panels',{{left,right}}, ...
                'panel_positions',[0.082,0.222,0.403,0.675;0.585,0.222,0.38,0.675]);
endfunction

function view = attach_key(view)
  if (! isfield(view,'panels'))
    view = struct('id',view.id,'panels',{{view}},'panel_positions',[0.083,0.222,0.882,0.675]);
  endif
  key_x = {};
  key_y = {};
  styles = {};
  colors = [];
  refs = [];
  notes = struct('label',{},'series',{},'position',{},'alignment',{});
  for panel = 1:numel(view.panels)
    plot_spec = view.panels{panel};
    for series = find(! cellfun(@isempty,plot_spec.labels))(:).'
      entry = numel(key_x)+1;
      column = mod(entry-1,4);
      row = 1.4-floor((entry-1)/4)*0.54;
      key_x{entry} = column+[0,0.17];
      key_y{entry} = [row,row];
      styles{entry} = plot_spec.series_style{series};
      colors(entry) = plot_spec.color_indices(series);
      if (isfield(plot_spec,'reference_series') && any(series==plot_spec.reference_series))
        refs(end+1) = entry;
      endif
      notes(entry) = struct('label',plot_spec.labels{series},'series',entry, ...
                            'position',[column+0.22,row],'alignment','left');
    endfor
    view.panels{panel}.labels = {};
  endfor
  key = line_view('','','','',key_x,key_y,{},'line');
  key.series_style = styles;
  key.color_indices = colors;
  key.reference_series = refs;
  key.annotations = notes;
  key.annotation_size = 5.2;
  key.hide_frame = true;
  key.x_limits = [0,4];
  key.y_limits = [0,1.6];
  view.panels{end+1} = key;
  view.panel_positions(end+1,:) = [0.095,0.019,0.87,0.085];
  view.canvas_aspect = 1.48;
endfunction

function data = log_values(data)
  data = cellfun(@(values) max(eps,values),data,'UniformOutput',false);
endfunction

function [studies, views] = kepler_time_studies()
  [roots, residual_view, conditioning_view] = root_study();
  [periods, period_view] = period_study();
  [limit, limit_view] = parabolic_limit();
  references = compare_conic_clocks();
  studies = struct('roots',roots,'periods',periods,'parabolic_limit',limit,'references',references);
  views = {residual_view,conditioning_view,period_view,limit_view};
endfunction

function [study, residual_view, conditioning_view] = root_study()
  log_mean = linspace(-13,log10(pi),101);
  log_gap = linspace(0,8,81).';
  means = 10.^log_mean;
  eccentricities = 1-10.^(-log_gap);
  residual = zeros(numel(eccentricities),numel(means));
  condition = residual;
  for row = 1:numel(eccentricities)
    e = eccentricities(row);
    [anomaly,residual(row,:)] = kepler_solver(means,e);
    condition(row,:) = 1./((1-e)+2*e*sin(anomaly/2).^2);
  endfor
  log_relative = log10(max(abs(residual)./means,eps/4));
  residual_view = map_view('roots','Kepler relative backward error', ...
                           'log10 M [M in rad]','-log10(1 - e)',log_mean,log_gap, ...
                           log_relative,'log10(|residual| / M)');
  conditioning_view = map_view('conditioning','Sensitivity of eccentric anomaly', ...
                               'log10 M [M in rad]','-log10(1 - e)',log_mean,log_gap, ...
                               log10(condition),'log10(dE/dM)');
  study = struct('mean_anomalies',means,'eccentricities',eccentricities,'residual',residual, ...
                 'sensitivity',condition,'relative_residual',abs(residual)./means);
endfunction

function [study, specification] = period_study()
  semimajor = logspace(log10(0.5),log10(4),12).';
  predicted = 2*pi*semimajor.^(3/2);
  measured = zeros(size(predicted));
  circular_quarter_error = measured;
  e = 0.45;
  for index = 1:numel(semimajor)
    a = semimajor(index);
    elements = struct('a',a,'e',e,'i',0,'raan',0,'argp',0,'nu',0);
    system = scenario_twobody(e);
    system.units = 'normalized (GM=1)';
    [system.positions,system.velocities] = elements_to_state(elements,1);
    options = struct('integrator','rk45','dt',0.02*a^(3/2),'max_step',0.05*a^(3/2), ...
                     'rtol',1e-11,'atol',1e-13,'t_end',1.2*predicted(index),'events',@positive_y_crossing);
    orbit = simulate(system,options);
    if (! strcmp(orbit.status,'terminated') || numel(orbit.events) != 1 || orbit.events.state(1) <= 0)
      error('OrbitLab:MissingPeriod','Ascending periapsis return was not found at a = %.8g',a);
    endif
    measured(index) = orbit.events.time;
    quarter = kepler_universal([a,0,0],[0,sqrt(1/a),0],predicted(index)/4,1);
    circular_quarter_error(index) = norm(quarter/a-[0,1,0]);
  endfor
  coefficients = polyfit(log(semimajor),log(measured),1);
  specification = line_view('third_law',sprintf('Kepler period scaling  |  slope %.6f',coefficients(1)), ...
                            'Semimajor axis [DU]','Orbital period [TU]',semimajor,[predicted,measured], ...
                            {'Kepler prediction','RK45 section return'},'loglog');
  specification.reference_series = 1;
  specification.series_style = { {},{'Marker','o','MarkerSize',6,'LineStyle','none'} };
  relative_error = abs(measured./predicted-1);
  error_scale = 10^floor(log10(max(eps,max(relative_error))));
  residual = line_view('','Relative period error','Semimajor axis [DU]', ...
                       sprintf('|T measured / T exact - 1| [× 10^%d]',round(log10(error_scale))), ...
                       semimajor,relative_error/error_scale,{},'semilogx');
  residual.color_indices = 2;
  residual.series_style = {{'LineWidth',1.8,'Marker','o','MarkerSize',4.5}};
  residual.x_limits = [min(semimajor)/1.12,max(semimajor)*1.12];
  residual.y_limits = [0,1.15*max(error_scale,max(relative_error))/error_scale];
  residual.x_ticks = [0.5,1,2,4];
  residual.x_tick_labels = {'0.5','1','2','4'};
  specification.x_limits = residual.x_limits;
  specification.x_ticks = residual.x_ticks;
  specification.x_tick_labels = residual.x_tick_labels;
  specification.legend_location = 'northwest';
  specification = struct('id','third_law','panels',{{specification,residual}}, ...
                         'panel_positions',[.101,.14,.395,.751;.598,.14,.366,.751]);
  study = struct('semimajor',semimajor,'eccentricity',e,'predicted',predicted,'measured',measured, ...
                 'slope',coefficients(1),'relative_error',relative_error, ...
                 'circular_quarter_error',circular_quarter_error);
endfunction

function [value, terminal, direction] = positive_y_crossing(~,state)
  value = state(2);
  terminal = true;
  direction = 1;
endfunction

function [study, specification] = parabolic_limit()
  gap = logspace(-8,-2,13).';
  elapsed = [-4,-1,1,4].';
  parabolic = scenario_twobody(1);
  [parabolic_position,parabolic_velocity] = kepler_universal(parabolic.positions,parabolic.velocities,elapsed,1);
  distance = zeros(numel(gap),2);
  speed = distance;
  for index = 1:numel(gap)
    for side = 1:2
      system = scenario_twobody(1+(2*side-3)*gap(index));
      [position,velocity] = kepler_universal(system.positions,system.velocities,elapsed,1);
      distance(index,side) = max(vecnorm(position-parabolic_position,2,2));
      speed(index,side) = max(vecnorm(velocity-parabolic_velocity,2,2));
    endfor
  endfor
  fit_ellipse = polyfit(log(gap),log(distance(:,1)),1);
  fit_hyperbola = polyfit(log(gap),log(distance(:,2)),1);
  specification = line_view('parabolic_limit','Approach to the parabolic trajectory', ...
                            '|e - 1|','Maximum position separation [DU]',gap, ...
                            [gap*distance(end,1)/gap(end),distance], ...
                            {'Unit-slope guide','Elliptic approach','Hyperbolic approach'},'loglog');
  specification.reference_series = 1;
  specification.series_style = { {'LineWidth',1.35}, ...
                                 {'Marker','o','MarkerSize',6.5,'LineStyle','none'}, ...
                                 {'Marker','+','MarkerSize',4.5,'LineStyle','none'} };
  study = struct('eccentricity_gap',gap,'elapsed',elapsed,'position_difference',distance, ...
                 'velocity_difference',speed,'position_slopes',[fit_ellipse(1),fit_hyperbola(1)]);
endfunction

function study = compare_conic_clocks()
  eccentricities = [0,0.6,0.95,1,1.5];
  elapsed = linspace(-4,4,49).';
  position_error = zeros(numel(elapsed),numel(eccentricities));
  velocity_error = position_error;
  for index = 1:numel(eccentricities)
    e = eccentricities(index);
    p = 1+e;
    system = scenario_twobody(e);
    [position,velocity] = kepler_universal(system.positions,system.velocities,elapsed,1);
    if (e < 1)
      anomaly = kepler_solver(elapsed*(1-e)^(3/2),e);
      true_anomaly = atan2(sqrt(1-e^2)*sin(anomaly),cos(anomaly)-e);
    elseif (e == 1)
      anomaly = kepler_solver(2*elapsed/p^(3/2),e);
      true_anomaly = 2*atan(anomaly);
    else
      anomaly = kepler_solver(elapsed*(e-1)^(3/2),e);
      true_anomaly = 2*atan(sqrt((e+1)/(e-1))*tanh(anomaly/2));
    endif
    radius = p./(1+e*cos(true_anomaly));
    planar_position = radius.*[cos(true_anomaly),sin(true_anomaly)];
    planar_velocity = [-sin(true_anomaly),e+cos(true_anomaly)]/sqrt(p);
    position_error(:,index) = vecnorm(position(:,1:2)-planar_position,2,2);
    velocity_error(:,index) = vecnorm(velocity(:,1:2)-planar_velocity,2,2);
  endfor
  study = struct('eccentricities',eccentricities,'elapsed',elapsed, ...
                 'position_error',position_error,'velocity_error',velocity_error);
endfunction

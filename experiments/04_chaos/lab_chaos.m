function [data, metrics, views, motion] = lab_chaos(config)
  [system,period] = scenario_figure_eight();
  eight = simulate(system,struct('integrator','rk45','rtol',1e-12,'atol',1e-14, ...
                                 'max_step',period/720,'t_end',period));
  tracks = arrayfun(@(index) reshape(eight.q(:,index,:),numel(eight.t),3),1:3,'UniformOutput',false);
  cycle = linspace(0,period,721).';
  choreography = zeros(numel(cycle),3);
  distances = choreography;
  for body = 1:3
    other = mod(body,3)+1;
    distances(:,body) = interp1(eight.t,vecnorm(tracks{body}-tracks{other},2,2),cycle,'spline');
    shift = mod(cycle+(body-1)*period/3,period);
    choreography(:,body) = vecnorm(interp1(eight.t,tracks{body},cycle,'spline') ...
                                   -interp1(eight.t,tracks{1},shift,'spline'),2,2);
  endfor
  data = struct('eight',eight,'tracks',{tracks},'period',period,'cycle',cycle, ...
                'choreography_error',choreography,'pair_distance',distances);
  [data.atlas_study,data.return_study] = chaos_studies(config);
  mass = data.atlas_study.overview.config.mass_ratio;
  rhs = @(time,state) cr3bp(time,state,mass);
  initial = [0.807;0;0;0.04;0.345;0];
  circle_rhs = @(time,state) two_body(time,state,1);
  circular = lyapunov(circle_rhs,[1;0;0;0;1;0],[1e-7;zeros(5,1)],24,0.5,struct());
  disturbed = lyapunov(rhs,initial,[1e-7;zeros(5,1)],24,0.5,struct());
  small_offset = lyapunov(rhs,initial,[1e-8;zeros(5,1)],24,0.25,struct('rtol',1e-11,'atol',1e-13));
  spectrum = lyapunov_spectrum(@(time,state) cr3bp_variational(time,state,mass),initial,24,0.5);
  data.circle = circular;
  data.ftle = disturbed;
  data.ftle_refined = small_offset;
  data.qr = spectrum;
  data.ftle_initial = initial;
  atlas = data.atlas_study;
  returns = data.return_study;
  metrics = struct('figure_eight_state_closure',norm(eight.y(end,:)-eight.y(1,:)), ...
                   'figure_eight_choreography_error',max(choreography(:)), ...
                   'figure_eight_minimum_pair_distance',min(distances(:)), ...
                   'circle_ftle',circular.exponent(end),'cr3bp_ftle',disturbed.exponent(end), ...
                   'cr3bp_ftle_refinement_delta',abs(small_offset.exponent(end)-disturbed.exponent(end)), ...
                   'qr_spectrum_sum',sum(spectrum.exponents(end,:)), ...
                   'section_crossings',rows(returns.crossings), ...
                   'section_max_jacobi_residual',max([0;returns.jacobi_residual]), ...
                   'basin_step_match',atlas.step_match,'basin_resolution_match',atlas.resolution_match, ...
                   'basin_zoom_horizon_reclassifications',nnz(atlas.late), ...
                   'basin_zoom_max_jacobi_residual',max([0;atlas.refined.jacobi_residual(:)]));
  views = chaos_views(data);
  motion = motion_view(eight.t,tracks,{'Body A','Body B','Body C'},'Barycentric inertial','DU');
endfunction

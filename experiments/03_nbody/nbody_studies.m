function [data, metrics] = nbody_studies(config)
  [binary,binary_check] = binary_study();
  [solar,circular,lunar,solar_tracks,solar_check,lunar_check] = solar_study(config.years);
  [scattering,encounter] = scattering_study(config.encounter_samples);
  [cloud,cluster] = cluster_study(config.cluster_bodies);
  benchmark = nbody_scaling(config.sizes,config.repeats,[0.15,0.25,0.4,0.55,0.7,0.9,1.15], ...
                            cloud.metadata.system);

  data = struct('binary',binary,'binary_check',binary_check,'solar',solar,'circular_reference',circular, ...
                'lunar',lunar,'solar_tracks',{solar_tracks},'solar_check',solar_check,'lunar_check',lunar_check, ...
                'scattering',scattering,'encounter',encounter,'cluster',cloud,'cluster_check',cluster, ...
                'benchmark',benchmark);
  metrics = struct('binary_max_position_error',max(binary_check.position_error), ...
                   'binary_convergence_order',binary_check.order, ...
                   'binary_max_momentum_error',binary_check.conservation.linear_momentum.max_absolute, ...
                   'binary_max_com_error',max(binary_check.conservation.center_of_mass_error), ...
                   'direct_vectorized_max_error',max(benchmark.relative_error(:,2)), ...
                   'direct_blocked_max_error',max(benchmark.relative_error(:,3)), ...
                   'tree_tight_rms_largest_cloud',benchmark.tree_error(end,1), ...
                   'tree_loose_rms_largest_cloud',benchmark.tree_error(end,end), ...
                   'lunar_max_isolated_error_km',max(lunar_check.integration_error_km), ...
                   'lunar_max_solar_difference_km',max(lunar_check.solar_difference_km), ...
                   'solar_max_de421_residual_km',max(vertcat(solar_check.residual_km{:})), ...
                   'solar_max_refinement_change_km',max(vertcat(solar_check.refinement_km{:})), ...
                   'scattering_events',sum(scattering.event_kind==1), ...
                   'scattering_sampled_minimum_distance',min(encounter.distances(:)), ...
                   'scattering_refined_minimum_distance',encounter.closest.distance, ...
                   'scattering_minimum_refinement_difference',encounter.refinement_difference, ...
                   'scattering_max_rotating_energy_error',max(abs(encounter.rotating_error)), ...
                   'scattering_scan_collisions',sum(encounter.outcome==1), ...
                   'scattering_scan_outbound',sum(encounter.outcome==2), ...
                   'cluster_min_half_mass_radius',min(cluster.radii(:,2)), ...
                   'cluster_initial_virial_ratio',cluster.virial_ratio(1), ...
                   'cluster_max_relative_energy_error',max(cluster.conservation.energy.relative), ...
                   'sampling_max_endpoint_difference',max(benchmark.sampling.endpoint_difference(:)));
endfunction

function [binary,study] = binary_study()
  system = scenario_binary_star();
  origin = [0.21,0.14,-0.13];
  boost = [0.033,-0.018,0.012];
  tilt = pi/4;
  system.positions += origin;
  system.velocities = system.velocities*[1,0,0;0,cos(tilt),sin(tilt);0,-sin(tilt),cos(tilt)] + boost;
  system.name = 'Tilted circular binary with uniform center-of-mass motion';
  system.frame = 'boosted_inertial';
  steps = 2*pi./[56;112;224;448];
  maximum = zeros(size(steps));
  energy = maximum;
  for index = 1:numel(steps)
    binary = checked_run(system,struct('integrator','verlet','dt',steps(index),'t_end',4*2*pi));
    center = origin+binary.t*boost;
    half_separation = 0.5*[cos(binary.t),cos(tilt)*sin(binary.t),sin(tilt)*sin(binary.t)];
    expected = cat(2,reshape(center-half_separation,[],1,3),reshape(center+half_separation,[],1,3));
    error_value = max(vecnorm(binary.q-expected,2,3),[],2);
    conservation = analyze_conservation(binary,struct('angular_momentum',1/4));
    maximum(index) = max(error_value);
    energy(index) = max(conservation.energy.relative);
  endfor
  fit = polyfit(log(steps),log(maximum),1);
  study = struct('steps',steps,'max_error',maximum,'energy_error',energy,'order',fit(1), ...
                 'center',center,'expected',expected,'position_error',error_value,'conservation',conservation);
endfunction

function [solar,circular,lunar,tracks,reference,moon] = solar_study(years)
  system = scenario_solar_system();
  settings = struct('integrator','rk45','dt',1/365.25,'max_step',1/365.25,'rtol',5e-11, ...
                    'atol',1e-13,'t_end',years);
  solar = checked_run(system,settings);
  circular_settings = settings;
  circular_settings.max_step = 0.01;
  circular = checked_run(scenario_solar_system('circular'),circular_settings);
  tracks = body_tracks(solar);
  constants = orbit_constants();
  au = constants.au_km;

  isolated = system;
  isolated.name = 'Isolated Earth-Moon pair from DE421';
  isolated.frame = 'Earth-Moon barycentric Ecliptic J2000';
  isolated.body_names = system.body_names(4:5);
  isolated.masses = system.masses(4:5);
  isolated.positions = system.positions(4:5,:);
  isolated.velocities = system.velocities(4:5,:);
  isolated.positions -= isolated.masses.'*isolated.positions/sum(isolated.masses);
  isolated.velocities -= isolated.masses.'*isolated.velocities/sum(isolated.masses);
  settings.t_end = min(0.25,years);
  lunar = checked_run(isolated,settings);
  position = diff(isolated.positions,1,1);
  velocity = diff(isolated.velocities,1,1);
  gm = isolated.G*sum(isolated.masses);
  lunar_tracks = body_tracks(lunar);
  relative = lunar_tracks{2}-lunar_tracks{1};
  exact = kepler_universal(position,velocity,lunar.t,gm);
  within = solar.t<=settings.t_end;
  moon_time = solar.t(within);
  relative_full = tracks{5}(within,:)-tracks{4}(within,:);
  moon = struct('time',moon_time,'relative_km',relative_full*au,'isolated_time',lunar.t, ...
                'isolated_relative_km',relative*au,'exact_km',exact*au, ...
                'solar_difference_km',au*vecnorm(relative_full-kepler_universal(position,velocity,moon_time,gm),2,2), ...
                'integration_error_km',au*vecnorm(relative-exact,2,2));

  settings.t_end = min(years,96/365.25);
  settings.max_step /= 2;
  settings.rtol /= 8;
  settings.atol /= 8;
  fine = checked_run(system,settings);
  reference = ephemeris_check(solar,fine,[4,6],au);
endfunction

function study = ephemeris_check(solar,fine,bodies,au)
  system = solar.metadata.system;
  names = system.body_names(bodies);
  days = cell(size(bodies));
  difference = days;
  refinement = days;
  for index = 1:numel(bodies)
    input = read_ephemeris(fullfile(orbitlab_root(),'data','ephemerides',[names{index},'.csv']));
    elapsed = input(:,1)-system.epoch;
    within = elapsed>=0 & elapsed/365.25<=fine.t(end);
    days{index} = elapsed(within);
    baseline = solar_at_dates(solar,bodies(index),days{index},au);
    refined = solar_at_dates(fine,bodies(index),days{index},au);
    difference{index} = vecnorm(refined-input(within,2:4),2,2);
    refinement{index} = vecnorm(refined-baseline,2,2);
  endfor
  study = struct('days',{days},'names',{names},'residual_km',{difference},'refinement_km',{refinement});
endfunction

function relative = solar_at_dates(result,body,days,au)
  position = reshape(result.q(:,body,:)-result.q(:,1,:),[],3)*au;
  velocity = reshape(result.v(:,body,:)-result.v(:,1,:),[],3)*(au/(365.25*86400));
  relative = interpolate_ephemeris([result.t*365.25,position,velocity],days);
endfunction

function [nominal,study] = scattering_study(count)
  [nominal,closest] = flyby(0.46,0.025,1e-10);
  [~,refined] = flyby(0.46,0.0125,1e-11);
  distances = vecnorm(nominal.q(:,1:2,:)-nominal.q(:,3,:),2,3);
  position = reshape(nominal.q(:,3,:),[],3);
  velocity = reshape(nominal.v(:,3,:),[],3);
  energy = sum(velocity.^2,2)/2-sum(0.5./distances,2);
  angular_momentum = cross(position,velocity,2);
  rotating = energy-angular_momentum(:,3);
  offsets = linspace(-1.5,1.5,count).';
  minimum = zeros(size(offsets));
  outcome = minimum;
  angle = NaN(size(offsets));
  for index = 1:count
    [run,approach] = flyby(offsets(index),0.05,3e-9);
    minimum(index) = approach.distance;
    final_position = run.y(end,7:8);
    final_velocity = run.y(end,16:17);
    if (strcmp(run.status,'terminated'))
      outcome(index) = 1;
    elseif (norm(final_position)>=4 && dot(final_position,final_velocity)>0)
      outcome(index) = 2;
      angle(index) = atan2d(final_velocity(2),final_velocity(1));
    endif
  endfor
  study = struct('closest',closest,'refinement_difference',abs(closest.distance-refined.distance), ...
                 'distances',distances,'kinetic',sum(velocity.^2,2)/2,'energy',energy, ...
                 'angular_momentum',angular_momentum(:,3),'rotating_error',rotating-rotating(1), ...
                 'offset',offsets,'minimum',minimum,'outcome',outcome,'angle',angle,'collision_radius',0.015);
endfunction

function [run,closest] = flyby(offset,step,tolerance)
  system = scenario_binary_star();
  system.name = 'Massless scattering in a circular binary';
  system.positions(end+1,:) = [-4,offset,0];
  system.velocities(end+1,:) = [1.1,0,0];
  system.masses(end+1) = 0;
  radius = 0.015;
  run = checked_run(system,struct('integrator','rk45','t_end',9,'max_step',step,'rtol',tolerance, ...
                                  'atol',tolerance/100,'events',@(time,state) encounter_events(state,radius)),'terminated');
  run.event_kind = 1+([run.events.index]>2);
  state = [run.y(1,:);run.y(end,:);reshape([run.events.state],columns(run.y),[]).'];
  times = [run.t(1);run.t(end);[run.events.time].'];
  distances = [vecnorm(state(:,7:9)-state(:,1:3),2,2),vecnorm(state(:,7:9)-state(:,4:6),2,2)];
  [distance,index] = min(distances(:));
  [sample,body] = ind2sub(size(distances),index);
  closest = struct('distance',distance,'time',times(sample),'state',state(sample,:),'body',body);
endfunction

function [value,terminal,sense] = encounter_events(state,radius)
  relative = state(7:9).'-reshape(state(1:6),3,2).';
  velocity = state(16:18).'-reshape(state(10:15),3,2).';
  value = [vecnorm(relative,2,2)-radius;sum(relative.*velocity,2)];
  terminal = [true;true;false;false];
  sense = [-1;-1;1;1];
endfunction

function [run,study] = cluster_study(count)
  system = struct('name','Subvirial softened Gaussian cluster','model','nbody','G',1, ...
                  'masses',ones(count,1)/count,'positions',randn(count,3),'velocities',randn(count,3), ...
                  'units','normalized (G=1, total mass=1)','frame','barycentric_inertial', ...
                  'params',struct('method','blocked','block_size',32,'softening',0.06));
  system.positions -= mean(system.positions,1);
  system.velocities -= mean(system.velocities,1);
  displacement = reshape(system.positions,count,1,3)-reshape(system.positions,1,count,3);
  separation = sqrt(sum(displacement.^2,3)+system.params.softening^2);
  potential = -sum(sum(triu(1./separation,1)))/count^2;
  system.velocities *= sqrt(0.25*abs(potential)/mean(sum(system.velocities.^2,2)));
  settings = struct('integrator','verlet','dt',0.01,'output_stride',2,'t_end',7);
  run = checked_run(system,settings);
  fine = checked_run(system,struct('integrator','verlet','dt',0.005,'output_stride',4,'t_end',7));
  system.params.softening = 0.12;
  smooth = checked_run(system,settings);
  radii = cluster_radii(run);
  [~,minimum] = min(radii(:,2));
  kinetic = reshape(sum(sum(run.v.^2,3),2),[],1)/(2*count);
  virial = zeros(size(kinetic));
  for index = 1:numel(virial)
    position = reshape(run.q(index,:,:),count,3);
    acceleration = nbody_acceleration(position,system.masses,system.G,run.metadata.system.params);
    virial(index) = sum(system.masses.*sum(position.*acceleration,2));
  endfor
  study = struct('radii',radii,'fine_radii',cluster_radii(fine),'smooth_radii',cluster_radii(smooth), ...
                 'virial_ratio',2*kinetic./abs(virial),'kinetic_potential_ratio',2*kinetic./abs(run.invariants.energy-kinetic), ...
                 'snapshots',unique([1,minimum,numel(run.t)]),'conservation',analyze_conservation(run));
endfunction

function quantiles = cluster_radii(result)
  sorted = sort(vecnorm(result.q-reshape(result.invariants.center_of_mass,[],1,3),2,3),2);
  quantiles = sorted(:,ceil(columns(sorted)*[0.25,0.5,0.75,0.9]));
endfunction

function tracks = body_tracks(result)
  tracks = arrayfun(@(body) reshape(result.q(:,body,:),[],3),1:size(result.q,2),'UniformOutput',false);
endfunction

function run = checked_run(system,settings,allowed)
  if (nargin<3), allowed = 'success'; endif
  run = simulate(system,settings);
  if (! any(strcmp(run.status,{'success',allowed})))
    error('OrbitLab:NBodyRunFailed','%s: %s',system.name,run.reason);
  endif
endfunction

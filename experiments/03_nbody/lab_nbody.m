function [data, metrics, views, motion] = lab_nbody(config)
  binary = simulate(scenario_binary_star(),struct('integrator','verlet','dt',0.014,'t_end',8*pi,'output_stride',4));
  binary_errors = analyze_conservation(binary);
  expected = 0.5*[cos(binary.t),sin(binary.t),zeros(size(binary.t))];
  binary_closure = max(vecnorm(binary.y(:,4:6)-expected,2,2));
  solar_system = scenario_solar_system();
  solar = simulate(solar_system,struct('integrator','rk45','dt',0.002,'rtol',3e-9, ...
                   'atol',1e-11,'t_end',config.years,'output_stride',2));
  circular = simulate(scenario_solar_system('circular'),struct('integrator','rk45','dt',0.002, ...
                       'rtol',3e-9,'t_end',config.years,'output_stride',2));
  earth_moon = solar_system;
  earth_moon.positions = solar_system.positions(4:5,:);
  earth_moon.velocities = solar_system.velocities(4:5,:);
  earth_moon.masses = solar_system.masses(4:5);
  earth_moon.positions -= earth_moon.masses.'*earth_moon.positions/sum(earth_moon.masses);
  earth_moon.velocities -= earth_moon.masses.'*earth_moon.velocities/sum(earth_moon.masses);
  lunar = simulate(earth_moon,struct('integrator','verlet','dt',0.00025,'t_end',0.25));
  encounter = scenario_binary_star();
  encounter.name = 'Massless scattering in a binary';
  encounter.positions(end+1,:) = [-4,0.46,0];
  encounter.velocities(end+1,:) = [1.1,0,0];
  encounter.masses(end+1) = 0;
  scattering = simulate(encounter,struct('integrator','rk45','t_end',9,'max_step',0.025,'collision_radius',0.015));
  closest_approach = min(min(vecnorm(scattering.q(:,1:2,:)-scattering.q(:,3,:),2,3)));
  cluster = scenario_binary_star();
  cluster.name = 'Softened random cluster';
  cluster.positions = randn(32,3);
  cluster.velocities = 0.16*randn(32,3);
  cluster.positions -= mean(cluster.positions);
  cluster.velocities -= mean(cluster.velocities);
  cluster.masses = ones(32,1)/32;
  cluster.params = struct('softening',0.06,'method','blocked','block_size',16);
  cloud = simulate(cluster,struct('integrator','verlet','dt',0.02,'t_end',6,'output_stride',2));
  radius = sqrt(sum(cloud.q.^2,3));
  sorted = sort(radius,2);
  benchmark = nbody_scaling(config.sizes,config.repeats,[0.25,0.5,0.8],cluster);
  planets = [1,2,3,4,6,7,8,9,10];
  tracks = arrayfun(@(index) reshape(solar.q(:,index,:),numel(solar.t),3),planets,'UniformOutput',false);
  x = cellfun(@(track) track(:,1),tracks,'UniformOutput',false);
  y = cellfun(@(track) track(:,2),tracks,'UniformOutput',false);
  labels = strrep(solar_system.body_names(planets),'_',' ');
  views = {line_view('solar','DE421-initialized solar system: barycentric ecliptic','x [AU]','y [AU]',x,y,labels,'orbit'), ...
           line_view('binary','Equal-mass circular binary: conservation','Time [TU]','Relative error',binary.t, ...
                     max(eps,[binary_errors.energy.relative,binary_errors.angular_momentum.relative]),{'Energy','Angular momentum'},'semilogy'), ...
           line_view('scaling','N-body acceleration performance','Number of bodies','Median time [s]',benchmark.sizes,benchmark.time,benchmark.methods,'loglog'), ...
           line_view('tree','Octree opening angle: direct-force comparison','Opening angle [rad]','Relative L2 acceleration error', ...
                     benchmark.theta,max(eps,benchmark.tree_error.'),arrayfun(@(count) sprintf('N=%d',count),benchmark.sizes,'UniformOutput',false),'semilogy'), ...
           line_view('scattering','Test-particle scattering: barycentric plane','x [DU]','y [DU]',num2cell(scattering.y(:,[1,4,7]),1), ...
                     scattering.y(:,[2,5,8]),{'Primary 1','Primary 2','Massless particle'},'orbit'), ...
           line_view('cluster','Softened cluster size evolution (softening 0.06 DU)','Time [TU]','Barycentric radius [DU]', ...
                     cloud.t,sorted(:,[8,16,24]),{'25% mass','50% mass','75% mass'}), ...
           line_view('lunar','Earth-Moon two-body study: barycentric plane','x [1000 km]','y [1000 km]', ...
                     num2cell(constants_scale(lunar.y(:,[1,4])),1),constants_scale(lunar.y(:,[2,5])),{'Earth','Moon'},'orbit')};
  sampling = benchmark.sampling;
  stride_labels = arrayfun(@(stride) sprintf('Stride %d',stride),sampling.stride,'UniformOutput',false);
  views{end+1} = line_view('sampling','Softened cluster: sampled energy error', ...
                           'Integration step [TU]','Peak relative energy error',sampling.step, ...
                           sampling.energy_error,stride_labels,'loglog');
  metrics = struct('binary_max_position_error',binary_closure, ...
                   'binary_max_momentum_error',binary_errors.linear_momentum.max_absolute, ...
                   'binary_max_com_error',max(binary_errors.center_of_mass_error), ...
                   'direct_vectorized_max_error',max(benchmark.relative_error(:,2)), ...
                   'scattering_events',numel(scattering.events),'scattering_sampled_minimum_distance',closest_approach, ...
                   'sampling_max_endpoint_difference',max(sampling.endpoint_difference(:)));
  data = struct('binary',binary,'solar',solar,'circular_reference',circular,'lunar',lunar, ...
                'scattering',scattering,'cluster',cloud,'benchmark',benchmark);
  motion = motion_view(solar.t,tracks,labels,'Barycentric Ecliptic J2000','AU','Julian yr');
endfunction

function scaled = constants_scale(series)
  scaled = series*orbit_constants().au_km/1000;
endfunction

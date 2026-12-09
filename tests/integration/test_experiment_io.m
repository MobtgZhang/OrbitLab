%!test
%! root = tempname(); mkdir(root);
%! cleanup = onCleanup(@() rmdir(root,'s'));
%! first = orbitlab('kepler',struct('output',root,'periods',1,'theme','dark','formats',{{'png','svg','pdf'}}));
%! second = orbitlab('kepler',struct('output',root,'periods',1,'plot',false,'area_eccentricity',0.95,'sector_count',5));
%! assert(! strcmp(first.directory,second.directory));
%! metadata = jsondecode(fileread(fullfile(first.directory,'metadata.json')));
%! assert(metadata.status,'success');
%! assert(metadata.figure_count,12);
%! image = imread(fullfile(first.directory,'figures','conics.png'));
%! assert(size(image),[2000,3200,3]);
%! assert(reshape(image(1,1,:),1,3),uint8([11,20,36]));
%! assert(exist(fullfile(first.directory,'figures','conics.svg'),'file'),2);
%! assert(exist(fullfile(first.directory,'figures','conics.pdf'),'file'),2);
%! for name = {'areas','inclination','hodograph','roots','conditioning','third_law','parabolic_limit','verlet_phase'}
%!   assert(exist(fullfile(first.directory,'figures',[name{1},'.png']),'file'),2);
%! endfor
%! states = load(fullfile(first.directory,'states.mat'));
%! assert(states.data.circle.t(end),2*pi);
%! raw = dlmread(fullfile(first.directory,'demo_verlet.csv'),',',1,0);
%! assert(columns(raw),8);
%! assert(raw(1,:),[0,1,0,0,1,0,0,0]);
%! assert(first.metrics.max_relative_kepler_residual<1e-12);
%! assert(first.metrics.max_relative_period_error<1e-8);
%! assert(first.metrics.third_law_exponent,1.5,1e-8);
%! assert(first.metrics.max_conic_position_difference<1e-11);
%! assert(first.metrics.max_conic_velocity_difference<1e-11);
%! assert(first.metrics.max_relative_areal_rate_error<1e-12);
%! windows = states.data.sectors.apsis_windows;
%! assert(windows.area,states.data.sectors.expected_area*ones(2,1),1e-12);
%! assert(windows.speed(1)/windows.speed(2),windows.radius(2)/windows.radius(1),1e-12);
%! assert(windows.angular_span(1)>windows.angular_span(2));
%! assert(first.metrics.max_element_roundtrip_position_error<1e-10);
%! assert(first.metrics.max_element_roundtrip_velocity_error<1e-10);
%! assert(states.data.parabolic_limit.position_slopes,[1,1],0.01);
%! stress = load(fullfile(second.directory,'states.mat'));
%! sectors = stress.data.sectors;
%! assert(max(abs(sectors.analytic_areas/sectors.expected_area-1))<1e-12);
%! assert(max(abs(sectors.polygon_areas/sectors.expected_area-1))<0.002);
%! assert(all(sectors.equal_angle_areas>0));
%! assert(sum(sectors.equal_angle_areas),5*sectors.expected_area,1e-10);

%!test
%! system = scenario_binary_star();
%! system.velocities = zeros(2,3);
%! result = simulate(system,struct('integrator','rk45','max_step',0.005,'t_end',3,'collision_radius',0.3));
%! assert(result.status,'terminated');
%! assert(result.events(1).kind,'collision');
%! assert(norm(result.y(end,1:3)-result.y(end,4:6)),0.3,1e-10);
%! assert(result.t(end),result.events(1).time);

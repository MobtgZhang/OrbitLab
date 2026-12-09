%!test
%! config = struct('dt',0.05,'periods',0.15);
%! data = integrator_accuracy(config);
%! assert(max(abs(data.orders-[1,1,2,4,2,2,5,4]))<0.3);
%! assert(max(data.reversibility([5,6,8]))<1e-12);
%! assert(data.step.*data.intervals.',repmat(data.duration,6,1),10*eps);
%! assert(data.cost,data.intervals.'*[1,1,2,4,2,1,7,6]);
%! assert(isnan(data.budgets.step(end,1)));
%! assert(data.budgets.error(end,4)<=data.budgets.limit(end));
%! assert(data.budgets.min_force_calls(end,3:8),[768,96,1536,768,168,288]);
%! assert(all(diff(data.pareto(:,1))>0) && all(diff(data.pareto(:,2))<0));
%! assert(all(diff(data.time_pareto(:,1))>0) && all(diff(data.time_pareto(:,2))<0));
%! assert(data.stability.last_step_before_growth([1,2,4,5,6]),[0,2,2.82,2,2],0.011);
%! assert(data.stability.stability_limit,[0,2,0,sqrt(8),2,2,0.997189,1.573402],1e-6);
%! assert(max(max(abs(data.stability.determinant(:,[2,5,6,8])-1)))<1e-12);
%! [smallest_step,index] = min(diff(data.periapsis.time{4}));
%! assert(abs(data.periapsis.time{4}(index))<0.01 && smallest_step<data.periapsis.passage_time/30);
%! assert(max(data.periapsis.position_error{4})<1e-8);
%! assert(max(data.periapsis.position_error{end})<1e-10);

%!test
%! [system,period] = scenario_figure_eight();
%! result = simulate(system,struct('rtol',1e-11,'atol',1e-13,'t_end',period));
%! diagnostics = analyze_conservation(result);
%! assert(norm(result.y(end,:)-result.y(1,:))<1e-6);
%! assert(diagnostics.linear_momentum.max_absolute<1e-10);

%!test
%! catalog = jpl_periodic_orbits();
%! mass = catalog.mass_ratio;
%! [points,spectra] = lagrange_points(mass);
%! for index = 1:5
%!   assert(norm(cr3bp(0,[points(index,:).';zeros(3,1)],mass))<1e-10);
%! endfor
%! assert(max(abs(real(spectra(4,:))))<1e-10);
%! [~,unstable] = lagrange_points(0.045);
%! assert(max(real(unstable(4,:)))>0.1);
%! orbit = periodic_orbit(catalog.states(end,:),catalog.period(end),mass,'halo');
%! assert(orbit.closure<1e-7);
%! assert(abs(orbit.period-catalog.period(end))<1e-7);
%! [~,~,potential] = cr3bp(0,orbit.initial,mass);
%! assert(2*potential-sumsq(orbit.initial(4:6)),catalog.jacobi(end),1e-8);
%! options = odeset('RelTol',1e-12,'AbsTol',1e-13);
%! delta = 1e-7*[1;-2;3;0;0;0];
%! [~,solution] = ode45(@(time,state) cr3bp(time,state,mass),[0,orbit.t(25)],orbit.initial+delta,options);
%! stm = reshape(orbit.stm(25,:),6,6);
%! assert(norm(solution(end,:).'-orbit.states(25,:).'-stm*delta)<2e-11);

%!test
%! root = fullfile(orbitlab_root(),'data','ephemerides');
%! for planet = {'earth','mars'}
%!   data = read_ephemeris(fullfile(root,[planet{1},'.csv']));
%!   truth = read_ephemeris(fullfile(root,[planet{1},'_reference.csv']));
%!   truth = truth(truth(:,1)<=data(end,1),:);
%!   [p,v] = interpolate_ephemeris(data,truth(:,1));
%!   assert(max(vecnorm(p-truth(:,2:4),2,2))<30);
%!   assert(max(vecnorm(v-truth(:,5:7),2,2))<2e-4);
%!   [p,v] = interpolate_ephemeris(data,data([1,end],1));
%!   assert(p,data([1,end],2:4),1e-8);
%!   assert(v,data([1,end],5:7),1e-10);
%! endfor

%!test
%! path = tempname();
%! cleanup = onCleanup(@() unlink(path));
%! response = sprintf(['Center body name: Sun (10)\nOutput units: KM-S\n' ...
%!   'Reference frame: Ecliptic of J2000.0\nOutput type: GEOMETRIC cartesian states\n' ...
%!   'JDTDB, Calendar Date (TDB), X, Y, Z, VX, VY, VZ,\n$$SOE\n' ...
%!   '2459051.5, A.D. 2020-Jul-21 00:00:00.0000, 1, 2, 3, -4, 5, 6,\n' ...
%!   '2459052.5, A.D. 2020-Jul-22 00:00:00.0000, 7, 8, 9, 10, 11, -12,\n$$EOE\n']);
%! write_text(path,response);
%! assert(read_ephemeris(path),[2459051.5,1,2,3,-4,5,6;2459052.5,7,8,9,10,11,-12]);
%! write_text(path,strrep(response,'KM-S','AU-D'));
%! fail('read_ephemeris(path)','Expected geometric Sun-centered');

%!test
%! output = tempname(); mkdir(output);
%! cleanup = onCleanup(@() rmdir(output,'s'));
%! basic = struct('plot',false,'output',output);
%! j2 = orbitlab('perturbations',basic);
%! assert(j2.metrics.j2_rate_relative_error<0.01);
%! assert(j2.metrics.drag_energy_change_km2_s2<0);
%! basic.periods = 5;
%! mercury = orbitlab('relativity',basic);
%! assert(mercury.metrics.refined_precession_arcsec_century,42.98,0.02);
%! assert(abs(mercury.metrics.newton_precession_arcsec_century)<0.01);

%!test
%! model = @(time,state) [state(2);-state(1)];
%! sample = lyapunov(model,[1;0],[0;1e-6],8,0.5);
%! assert(abs(sample.exponent(end))<1e-6);
%! times = (0:0.1:35).';
%! bounded = resonance_angle(times,0.5*sin(times));
%! circulation = resonance_angle(times,0.5*times);
%! assert(bounded.classification,'bounded during run');
%! assert(circulation.classification,'circulating during run');

%!test
%! output = tempname(); mkdir(output);
%! cleanup = onCleanup(@() rmdir(output,'s'));
%! run = orbitlab('nbody',struct('output',output,'plot',false,'years',0.08, ...
%!                               'sizes',[16,32],'repeats',1,'cluster_bodies',24,'encounter_samples',9));
%! archive = load(fullfile(run.directory,'states.mat'));
%! data = archive.data;
%! assert(numel(archive.views),13);
%! assert(run.metrics.binary_convergence_order,2,0.02);
%! assert(run.metrics.binary_max_com_error<1e-12);
%! assert(run.metrics.binary_max_momentum_error<1e-12);
%! assert(run.metrics.direct_vectorized_max_error<1e-14);
%! assert(run.metrics.direct_blocked_max_error<1e-14);
%! assert(run.metrics.solar_max_de421_residual_km>run.metrics.solar_max_refinement_change_km);
%! assert(run.metrics.lunar_max_isolated_error_km<0.02);
%! assert(run.metrics.lunar_max_solar_difference_km>100);
%! assert(run.metrics.scattering_refined_minimum_distance,0.08534527,1e-7);
%! assert(run.metrics.scattering_refined_minimum_distance<run.metrics.scattering_sampled_minimum_distance);
%! assert(run.metrics.scattering_minimum_refinement_difference<1e-7);
%! assert(run.metrics.scattering_max_rotating_energy_error<1e-7);
%! assert(data.cluster_check.kinetic_potential_ratio(1),0.25,1e-14);
%! assert(data.cluster_check.virial_ratio(1)>0.25);
%! assert(all(data.cluster_check.radii(:,2)>=data.cluster_check.radii(:,1)));
%! assert(run.metrics.sampling_max_endpoint_difference,0);
%! assert(data.benchmark.sampling.force_calls,repmat(data.benchmark.sampling.force_calls(:,1),1,3));
%!test
%! output = tempname(); mkdir(output);
%! cleanup = onCleanup(@() rmdir(output,'s'));
%! options = struct('output',output,'plot',false,'grid',17,'zoom_grid',17,'section_horizon',3,'horizon',1);
%! run = orbitlab('chaos',options);
%! archive = load(fullfile(run.directory,'states.mat'));
%! atlas = archive.data.atlas_study;
%! assert(run.metrics.figure_eight_state_closure<1e-6);
%! assert(run.metrics.figure_eight_choreography_error<1e-6);
%! assert(abs(archive.data.ftle.exponent(40)-archive.data.ftle_refined.exponent(80))<0.01);
%! assert(abs(run.metrics.qr_spectrum_sum)<1e-7);
%! assert(run.metrics.section_crossings>0 && run.metrics.section_max_jacobi_residual<1e-6);
%! assert(all(archive.data.return_study.crossings(:,5)>0));
%! assert(atlas.zoom.step,2*atlas.refined.step,1e-15);
%! assert(atlas.zoom.renormalization_interval,atlas.refined.renormalization_interval);
%! assert(all(isnan(atlas.refined.ftle(atlas.refined.class!=0))));

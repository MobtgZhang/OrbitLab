%!test
%! p = [1,2,3;4,5,6]; v = -p;
%! assert(pack_state(p,v),[(1:6).';-(1:6).']);
%! result = simulate(scenario_binary_star(),struct('t_end',0));
%! assert(result.positions,scenario_binary_star().positions);
%! assert(size(result.q),[1,2,3]);
%! assert(result.status,'success');

%!test
%! opts = struct('integrator','rk4','dt',0.01,'t_end',2*pi,'output_stride',19);
%! result = simulate(scenario_twobody(),opts);
%! assert(result.t(end),2*pi);
%! assert(result.stats.accepted_steps,ceil(2*pi/opts.dt));
%! assert(norm(result.y(end,1:3)-[1,0,0])<1e-6);

%!test
%! call = @(time,state) [state(2);-state(1)];
%! [section,result] = poincare_section(call,[0;1],struct('t_end',13,'max_step',0.15),1,0,1);
%! assert(section.t,[2*pi;4*pi],1e-7);
%! assert(max(abs(section.states(:,1)))<1e-10);
%! assert(result.status,'success');

%!test
%! opts = struct('dt',2,'t_end',2,'rtol',1e-12,'atol',1e-14);
%! result = propagate(@(time,state) state,1,opts);
%! assert(result.stats.rejected_steps>0);
%! assert(result.y(end),exp(2),2e-11);
%! opts.max_steps = 1;
%! result = propagate(@(time,state) state,1,opts);
%! assert(result.status,'failed');

%!error <separable> propagate(@(time,state) state,[1;1],struct('integrator','verlet'))
%!error <Invalid step> propagate(@(time,state) state,1,struct('dt',0))
%!test
%! rhs = @(time,state) [state(2);-state(1)];
%! terminal = @(time,state) deal(time-8,true,1);
%! opts = struct('t_end',13,'max_step',0.08,'events',terminal);
%! [section,run] = poincare_section(rhs,[0;1],opts,1,0,1);
%! assert(section.t,2*pi,1e-7);
%! assert(section.states,[0,1],1e-7);
%! assert(run.t(end),8,1e-10);
%! assert(run.events(end).index,2);
%! opts.t_end = 1;
%! empty_section = poincare_section(rhs,[0;1],opts,1,0,1);
%! assert(size(empty_section.states),[0,2]);

%!test
%! mass = 0.01215;
%! [state,allowed] = cr3bp_section_state([0.9,1.2],[0.1,1],mass,3.05);
%! assert(allowed,[true,false]);
%! assert(state(5,1)>0 && isnan(state(5,2)));
%! assert(2*cr3bp_potential(state(1:3,1),mass)-sum(state(4:6,1).^2),3.05,1e-14);
%! opts = struct('mass_ratio',mass,'jacobi',3.05,'collision_radii',[.025,.015], ...
%!               'escape_radius',2,'t_end',0.25,'dt',0.00625);
%! basin = escape_basin([0.9,1-mass-0.005,1.2],[0.1,1],opts);
%! assert(basin.class(1,1:2),[0,2]);
%! assert(basin.class(2,3),5);
%! assert(basin.time(1,2),0);
%! assert(isfinite(basin.ftle(1,1)) && isnan(basin.ftle(1,2)) && isnan(basin.time(2,3)));
%! assert(basin.jacobi_residual(1,1)<1e-7);
%! opts.t_end = 0.2548652499999999;
%! base = escape_basin(0.9,0.1,opts);
%! opts.dt = base.step/2;
%! fine = escape_basin(0.9,0.1,opts);
%! assert(fine.step,base.step/2);

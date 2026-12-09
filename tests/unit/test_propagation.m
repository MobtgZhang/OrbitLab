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

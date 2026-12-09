%!test
%! for e = [0,0.6,0.95,0.9999,1,1.5,3]
%!   [anomaly,residual] = kepler_solver(linspace(-12,12,61),e);
%!   assert(max(abs(residual))<1e-12);
%!   assert(all(diff(anomaly)>0));
%! endfor

%!test
%! e = 1-1e-8;
%! means = [1e-24,1e-18,1e-13,1e-11,1e-8];
%! [anomaly,residual] = kepler_solver([-fliplr(means),0,means],e);
%! positive = anomaly(7:end);
%! reconstructed = (1-e)*positive + e*(positive.^3/6-positive.^5/120+positive.^7/5040);
%! assert(max(abs(reconstructed./means-1))<1e-11);
%! assert(max(abs(residual(7:end))./means)<1e-13);
%! assert(anomaly(1:5),-fliplr(positive));
%! assert(all(diff(anomaly)>0));
%! assert(kepler_solver(8*pi+0.2,e),8*pi+kepler_solver(0.2,e),1e-13);

%!test
%! for e = [0,0.5,1,1.5]
%!   for inclination = [0,0.4,pi]
%!     input = struct('p',1.4,'e',e,'i',inclination,'raan',0.3,'argp',1.4,'nu',0.2);
%!     [position,velocity] = elements_to_state(input,1);
%!     output = state_to_elements(position,velocity,1);
%!     [round_pos,round_vel] = elements_to_state(output,1);
%!     assert(norm([round_pos-position,round_vel-velocity])<1e-10);
%!   endfor
%! endfor

%!test
%! for e = [0,0.8,1,2]
%!   start = scenario_twobody(e);
%!   opts = struct('integrator','rk45','rtol',1e-12,'atol',1e-14,'t_end',-2.3);
%!   result = simulate(start,opts);
%!   [p,v] = kepler_universal(start.positions,start.velocities,opts.t_end,1);
%!   assert(norm(result.y(end,:)-[p,v])<3e-11);
%! endfor

%!error <Radial trajectories> state_to_elements([1,0,0],[1,0,0],1)
%!error <outside the physical> elements_to_state(struct('p',2,'e',1,'i',0,'raan',0,'argp',0,'nu',pi),1)

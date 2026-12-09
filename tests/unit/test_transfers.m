%!test
%! for pair = [1,4;4,1].'
%!   transfer = hohmann(pair(1),pair(2),1);
%!   [position,velocity] = kepler_universal([pair(1),0,0],transfer.initial_velocity,transfer.time,1);
%!   assert(position,[-pair(2),0,0],1e-12);
%!   assert(velocity,transfer.end_velocity,1e-12);
%!   assert(all(sign(transfer.burns)==sign(diff(pair))));
%! endfor
%! assert(plane_change(4,4,pi/3),4,1e-13);
%! assert(mass_ratio_for_burn(0,300),1);
%! assert(bi_elliptic(1,16,200,1).delta_v<hohmann(1,16,1).delta_v);

%!test
%! start = [1,0,0]; finish = [0,1,0];
%! short = lambert_solver(start,finish,pi/2,1);
%! assert(short.initial_velocity,[0,1,0],1e-12);
%! long = lambert_solver(start,finish,3*pi/2,1,struct('direction','retrograde'));
%! assert(long.initial_velocity,[0,-1,0],1e-12);
%! for branch = {'lower_z','upper_z'}
%!   multi = lambert_solver(start,finish,9,1,struct('revolutions',1,'branch',branch{1}));
%!   assert(multi.endpoint_error<1e-7);
%! endfor
%! hyperbolic = lambert_solver(start,finish,0.3,1);
%! assert(hyperbolic.endpoint_error<1e-7);

%!test
%! semimajor = 3; eccentricity = 0.4; anomaly = 2*pi/3; gm = 2;
%! mean_motion = sqrt(gm/semimajor^3);
%! minor = semimajor*sqrt(1-eccentricity^2);
%! start = [semimajor*(1-eccentricity),0,0];
%! finish = [semimajor*(cos(anomaly)-eccentricity),minor*sin(anomaly),0];
%! flight_time = (anomaly-eccentricity*sin(anomaly))/mean_motion;
%! transfer = lambert_solver(start,finish,flight_time,gm);
%! assert(transfer.initial_velocity,[0,minor*mean_motion/(1-eccentricity),0],1e-11);
%! assert(transfer.final_velocity,mean_motion*[-semimajor*sin(anomaly),minor*cos(anomaly),0] ...
%!        /(1-eccentricity*cos(anomaly)),1e-11);

%!error <noncollinear> lambert_solver([1,0,0],[-1,0,0],pi,1)
%!error <below the minimum> lambert_solver([1,0,0],[0,1,0],2,1,struct('revolutions',1))

%!test
%! mask = pareto_front([0,3;1,1;3,0;2,2;1,1;NaN,0]);
%! assert(mask,logical([1;1;1;0;1;0]));

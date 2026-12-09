%!test
%! [x,y,z] = ndgrid(-3:3,-3:3,-1:1);
%! p = [x(:),y(:),z(:)] + 0.1*sin((1:numel(x)).')*[1,2,3];
%! m = 1+cos((1:rows(p)).');
%! m(4) = 0;
%! a = nbody_acceleration(p,m,1,struct('softening',0.08));
%! for mode = {'vectorized','blocked','tree'}
%!   b = nbody_acceleration(p,m,1,struct('method',mode{1},'theta',0,'block_size',7,'softening',0.08));
%!   assert(norm(a-b,'fro')<1e-12);
%! endfor
%! assert(norm(m.'*a)<1e-12);

%!test
%! p = [0,0,0;2,0,0];
%! a = nbody_acceleration(p,[1;0],1);
%! assert(a,[0,0,0;-0.25,0,0]);

%!test
%! y = [1;0.1;0.05;0.05;1;0.01];
%! assert(perturbed_orbit(0,y,struct('gm',1,'J2',0)),two_body(0,y,1));
%! drag = struct('rho_ref',0.1,'ref_radius',1,'scale_height',0.5,'cd_area_mass',0.2,'rotation',0);
%! result = perturbed_orbit(0,y,struct('gm',1,'drag',drag))-two_body(0,y,1);
%! assert(dot(y(4:6),result(4:6))<0);

%!test
%! mass = 0.012150585609624;
%! state = [0.7;0.2;0.1;0.1;-0.3;0.05];
%! [~,jacobian] = cr3bp(0,state,mass);
%! differences = zeros(6);
%! for index = 1:6
%!   step = 1e-6*eye(6)(:,index);
%!   differences(:,index) = (cr3bp(0,state+step,mass)-cr3bp(0,state-step,mass))/(2e-6);
%! endfor
%! assert(norm(jacobian-differences,Inf)<1e-8);
